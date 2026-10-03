import 'dart:async';
import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/core/models/bank_card_model.dart';
import 'package:adminlinks/core/models/bank_card_model.dart';
import 'package:adminlinks/core/models/link_catalog_model.dart';
import 'package:adminlinks/data/datasources/local/access_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/bank_card_repository.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class CardsScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const CardsScreen({super.key, this.onMenuPressed});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _bankCards = [];
  List<Map<String, dynamic>> _bankCategories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final cards = await getIt<BankCardRepository>()
          .getBankCards(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => <BankCardModel>[], (c) => c));
      final bankCats = await getIt<CategoryRepository>()
          .getCategoriesByType('card')
          .then((r) => r.fold((_) => <LinkCatalogModel>[], (c) => c));

      if (!mounted) return;
      setState(() {
        _bankCards = cards.map((c) => c.toMap()).toList();
        _bankCategories = bankCats.map((c) => c.toMap()).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    if (isError) {
      _showErrorSnackbar(message);
    } else {
      _showSuccessSnackbar(message);
    }
  }

  // 🛡 دسترسی به کارت‌های بانکی بر اساس page_type
  bool get _canAccessCardNumber =>
      getIt<AccessLocalStorage>().canAccessCardNumber;

  // ============================================================
  // 💳 انتخاب بانک
  // ============================================================
  void _showAddBankCardBottomSheet() {
    if (_bankCategories.isEmpty) {
      _showErrorSnackbar('هیچ بانکی برای انتخاب وجود ندارد');
      return;
    }

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 90,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(
                  Typicons.credit_card,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'انتخاب بانک',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFA000).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFFFA000).withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Typicons.info_outline,
                                size: 18,
                                color: Color(0xFFFFA000),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${_bankCategories.length} بانک موجود',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFE65100),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount = (constraints.maxWidth / 90)
                                .floor();
                            if (crossAxisCount < 3) crossAxisCount = 3;
                            if (crossAxisCount > 5) crossAxisCount = 5;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.7,
                                  ),
                              itemCount: _bankCategories.length,
                              itemBuilder: (context, index) {
                                final bank = _bankCategories[index];
                                final linkCount = _bankCards
                                    .where(
                                      (card) =>
                                          card['icon_url'] == bank['icon_url'],
                                    )
                                    .length;
                                final isAdded = linkCount > 0;

                                return _buildBankOption(
                                  bank: bank,
                                  isAdded: isAdded,
                                  linkCount: linkCount,
                                  onTap: () {
                                    Navigator.of(modalSheetContext).pop();
                                    _showCreateBankCardBottomSheet(bank);
                                  },
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  Widget _buildBankOption({
    required Map<String, dynamic> bank,
    required bool isAdded,
    required int linkCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isAdded ? const Color(0xFFFFA000) : Colors.grey.shade200,
            width: isAdded ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isAdded
                  ? const Color(0xFFFFA000).withOpacity(0.2)
                  : Colors.grey.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade50,
                      border: Border.all(
                        color: isAdded
                            ? const Color(0xFFFFA000)
                            : Colors.grey.shade200,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        bank['icon_url'] ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFFFA000).withOpacity(0.1),
                            child: const Icon(
                              Typicons.credit_card,
                              size: 26,
                              color: Color(0xFFFFA000),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bank['name_fa'] ?? '',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isAdded ? FontWeight.bold : FontWeight.w500,
                      color: isAdded
                          ? const Color(0xFFE65100)
                          : const Color(0xFF1A237E),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isAdded)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFA000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$linkCount',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 💳 ایجاد کارت جدید
  // ============================================================
  void _showCreateBankCardBottomSheet(Map<String, dynamic> bank) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    final existingCount = _bankCards
        .where((card) => card['icon_url'] == bank['icon_url'])
        .length;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 110,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      bank['icon_url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Typicons.credit_card,
                          size: 32,
                          color: Color(0xFFFFA000),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                bank['name_fa'] ?? 'افزودن کارت بانکی',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: CreateBankCardForm(
                      bank: bank,
                      existingCount: existingCount,
                      initialFullname: getIt<UserLocalStorage>().userFullName,
                      onSave:
                          ({
                            required String cardNumber,
                            required String shabaNumber,
                            required String fullname,
                          }) async {
                            await _createBankCard(
                              profileId: getIt<UserLocalStorage>().userId,
                              cardNumber: cardNumber,
                              shabaNumber: shabaNumber,
                              iconUrl: bank['icon_url'] ?? '',
                              nameFa: bank['name_fa'] ?? '',
                              fullname: fullname,
                            );
                          },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // ============================================================
  // ✏️ ویرایش کارت
  // ============================================================
  void _showEditBankCardBottomSheet(Map<String, dynamic> card) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 110,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      card['icon_url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Typicons.credit_card,
                          size: 32,
                          color: Color(0xFFFFA000),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                card['name_fa'] ?? 'ویرایش کارت بانکی',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: EditBankCardForm(
                      card: card,
                      onSave:
                          ({
                            required String cardNumber,
                            required String shabaNumber,
                            required String fullname,
                          }) async {
                            await _updateBankCard(
                              documentId: card['id'],
                              cardNumber: cardNumber,
                              shabaNumber: shabaNumber,
                              fullname: fullname,
                            );
                          },
                      onDelete: () async {
                        await _deleteBankCard(card['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // ============================================================
  // 💾 CRUD
  // ============================================================
  Future<void> _createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    // 🛡 برای ثبت کارت بانکی نیاز به دسترسی cardnumber است
    if (!_canAccessCardNumber) {
      _showErrorSnackbar('برای ثبت کارت بانکی به دسترسی cardnumber نیاز دارید');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newCard = await getIt<BankCardRepository>().createBankCard(
        profileId: profileId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        iconUrl: iconUrl,
        nameFa: nameFa,
        fullname: fullname,
      );

      newCard.fold(
        (_) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          _showErrorSnackbar('خطا در افزودن کارت');
        },
        (card) {
          if (!mounted) return;
          setState(() {
            _bankCards.add(card.toMap());
            _isLoading = false;
          });
          _showSuccessSnackbar('کارت با موفقیت اضافه شد');
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _updateBankCard({
    required String documentId,
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  }) async {
    setState(() => _isLoading = true);

    try {
      final success = (await getIt<BankCardRepository>().updateBankCard(
        documentId: documentId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        fullname: fullname,
      )).isRight();

      if (success) {
        if (!mounted) return;
        setState(() {
          final index = _bankCards.indexWhere(
            (card) => card['id'] == documentId,
          );
          if (index != -1) {
            _bankCards[index]['card_number'] = cardNumber;
            _bankCards[index]['shaba_number'] = shabaNumber;
            _bankCards[index]['fullname'] = fullname;
          }
          _isLoading = false;
        });
        _showSuccessSnackbar('کارت با موفقیت ویرایش شد');
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در ویرایش کارت');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _deleteBankCard(String documentId) async {
    setState(() => _isLoading = true);

    try {
      final success = (await getIt<BankCardRepository>().deleteBankCard(
        documentId,
      )).isRight();

      if (success) {
        if (!mounted) return;
        setState(() {
          _bankCards.removeWhere((card) => card['id'] == documentId);
          _isLoading = false;
        });
        _showSuccessSnackbar('کارت با موفقیت حذف شد');
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در حذف کارت');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  // ============================================================
  // 🎨 AppBar
  // ============================================================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Typicons.menu),
        onPressed: widget.onMenuPressed,
        tooltip: 'منو',
      ),
      title: const Text(
        'کارت‌های بانکی',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Typicons.arrows_cw, size: 20),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ============================================================
  // 🎯 Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildCardsBody(),
      floatingActionButton: _canAccessCardNumber
          ? FloatingActionButton.extended(
              onPressed: _showAddBankCardBottomSheet,
              backgroundColor: Colors.transparent,
              elevation: 0,
              extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
              label: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFA000).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Typicons.plus_outline, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'افزودن کارت',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildCardsBody() {
    if (_bankCards.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFFFFA000),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _buildAccessInfo(),
            const SizedBox(height: 40),
            _buildEmptyState(),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFFFFA000),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _buildAccessInfo(),
          _buildStatsRow(),
          const SizedBox(height: 16),
          ..._bankCards.asMap().entries.map((entry) {
            return _buildBankCardWidget(entry.value, entry.key + 1);
          }),
        ],
      ),
    );
  }

  // ============================================================
  // 📊 آمار
  // ============================================================
  Widget _buildStatsRow() {
    final uniqueBanks = _bankCards.map((c) => c['icon_url']).toSet().length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Typicons.credit_card,
            label: 'کل کارت‌ها',
            value: '${_bankCards.length}',
            color: const Color(0xFFFFA000),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Typicons.th_list,
            label: 'بانک‌ها',
            value: '$uniqueBanks',
            color: const Color(0xFF00897B),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📌 کارت سطح دسترسی
  // ============================================================
  Widget _buildAccessInfo() {
    final granted = _canAccessCardNumber;

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: granted
              ? [Colors.green.shade50, Colors.green.shade100.withOpacity(0.5)]
              : [Colors.red.shade50, Colors.red.shade100.withOpacity(0.5)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: granted ? Colors.green.shade300 : Colors.red.shade300,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: granted ? Colors.green.shade100 : Colors.red.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              granted ? Typicons.check_outline : Typicons.cancel,
              color: granted ? Colors.green.shade700 : Colors.red.shade700,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  granted
                      ? 'دسترسی ثبت کارت فعال است'
                      : 'دسترسی ثبت کارت غیرفعال',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: granted
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  granted
                      ? 'می‌توانید کارت‌های بانکی خود را ثبت و ویرایش کنید'
                      : 'برای ثبت کارت بانکی به دسترسی cardnumber نیاز دارید',
                  style: TextStyle(
                    fontSize: 11,
                    color: granted
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎯 خالی
  // ============================================================
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFFFFA000).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Typicons.credit_card,
              size: 60,
              color: Color(0xFFFFA000),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'هنوز کارتی اضافه نکرده‌ای',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'برای شروع، روی دکمه پایین کلیک کن',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 💳 کارت بانکی واقع‌گرایانه
  // ============================================================
  Widget _buildBankCardWidget(Map<String, dynamic> card, int index) {
    final cardNumber = card['card_number']?.toString() ?? '';
    final shabaNumber = card['shaba_number']?.toString() ?? '';
    final fullname = card['fullname']?.toString() ?? '';
    final bankName = card['name_fa']?.toString() ?? '';
    final iconUrl = card['icon_url']?.toString() ?? '';

    // فرمت‌بندی شماره کارت (هر ۴ رقم)
    final formattedCard = _formatCardNumber(cardNumber);

    return GestureDetector(
      onTap: () => _showEditBankCardBottomSheet(card),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getCardGradientColor(index).first,
              _getCardGradientColor(index).last,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _getCardGradientColor(index).first.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // دایره‌های تزئینی
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),

            // محتوا
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // هدر: بانک + شماره
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            iconUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Typicons.credit_card,
                                color: _getCardGradientColor(index).first,
                                size: 24,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          bankName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Typicons.pencil,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // شماره کارت
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'شماره کارت',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          formattedCard,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // فوتر: نام + شبا کوتاه
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'صاحب کارت',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              fullname.isNotEmpty ? fullname : '—',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (shabaNumber.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              'IR…${shabaNumber.length > 6 ? shabaNumber.substring(shabaNumber.length - 6) : shabaNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // فرمت‌بندی شماره کارت
  String _formatCardNumber(String number) {
    final cleaned = number.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 16) return number;
    return '${cleaned.substring(0, 4)}  '
        '${cleaned.substring(4, 8)}  '
        '${cleaned.substring(8, 12)}  '
        '${cleaned.substring(12, 16)}';
  }

  // رنگ‌های گرادیانت بر اساس index
  List<Color> _getCardGradientColor(int index) {
    final gradients = [
      [const Color(0xFF283593), const Color(0xFF1A237E)], // نیوی آبی
      [const Color(0xFF00695C), const Color(0xFF004D40)], // سبز تیره
      [const Color(0xFFB71C1C), const Color(0xFF7F0000)], // قرمز
      [const Color(0xFF4A148C), const Color(0xFF38006B)], // بنفش
      [const Color(0xFFE65100), const Color(0xFFBF360C)], // نارنجی
      [const Color(0xFF006064), const Color(0xFF00363A)], // فیروزه‌ای تیره
      [const Color(0xFF37474F), const Color(0xFF263238)], // خاکستری
    ];
    return gradients[(index - 1) % gradients.length];
  }
}

class CreateBankCardForm extends StatefulWidget {
  final Map<String, dynamic> bank;
  final int existingCount;
  final String initialFullname;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;

  const CreateBankCardForm({
    super.key,
    required this.bank,
    required this.existingCount,
    required this.initialFullname,
    required this.onSave,
  });

  @override
  State<CreateBankCardForm> createState() => _CreateBankCardFormState();
}

class _CreateBankCardFormState extends State<CreateBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController();
    shabaController = TextEditingController();
    fullnameController = TextEditingController(text: widget.initialFullname);
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $message'), backgroundColor: Colors.red),
    );
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    final shaba = shabaController.text.trim();
    final fullname = fullnameController.text.trim();

    if (cardNumber.isEmpty) return _showError('لطفاً شماره کارت را وارد کنید');
    if (shaba.isEmpty) return _showError('لطفاً شماره شبا را وارد کنید');
    if (fullname.isEmpty) return _showError('لطفاً نام کامل را وارد کنید');

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shaba,
      fullname: fullname,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (widget.existingCount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: Text(
                'تعداد کارت‌های این بانک: ${widget.existingCount}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          ),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: 6104-3386-8921-2872',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: IR160120010000005060632627',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: میلاد حیدرلو',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('افزودن کارت', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditBankCardForm extends StatefulWidget {
  final Map<String, dynamic> card;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditBankCardForm({
    super.key,
    required this.card,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditBankCardForm> createState() => _EditBankCardFormState();
}

class _EditBankCardFormState extends State<EditBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController(
      text: widget.card['card_number'] ?? '',
    );
    shabaController = TextEditingController(
      text: widget.card['shaba_number'] ?? '',
    );
    fullnameController = TextEditingController(
      text: widget.card['fullname'] ?? '',
    );
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    if (cardNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً شماره کارت را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shabaController.text.trim(),
      fullname: fullnameController.text.trim(),
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
