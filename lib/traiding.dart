import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ==================== مدل‌ها ====================

class Account {
  final String id;
  final String name;
  final String platform;
  final double balance;
  final double equity;
  final double margin;
  final double freeMargin;
  final double profit;

  Account({
    required this.id,
    required this.name,
    required this.platform,
    required this.balance,
    required this.equity,
    required this.margin,
    required this.freeMargin,
    required this.profit,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown',
      platform: json['platform'] ?? 'MT5',
      balance: (json['balance'] ?? 0).toDouble(),
      equity: (json['equity'] ?? 0).toDouble(),
      margin: (json['margin'] ?? 0).toDouble(),
      freeMargin: (json['freeMargin'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
    );
  }
}

class Order {
  final String id;
  final String symbol;
  final String type;
  final double volume;
  final double openPrice;
  final double closePrice;
  final double profit;
  final String openTime;
  final String closeTime;
  final double commission;
  final double swap;

  Order({
    required this.id,
    required this.symbol,
    required this.type,
    required this.volume,
    required this.openPrice,
    required this.closePrice,
    required this.profit,
    required this.openTime,
    required this.closeTime,
    required this.commission,
    required this.swap,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      symbol: json['symbol'] ?? 'Unknown',
      type: json['type'] ?? 'Unknown',
      volume: (json['volume'] ?? 0).toDouble(),
      openPrice: (json['openPrice'] ?? 0).toDouble(),
      closePrice: (json['closePrice'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
      openTime: json['openTime'] ?? '',
      closeTime: json['closeTime'] ?? '',
      commission: (json['commission'] ?? 0).toDouble(),
      swap: (json['swap'] ?? 0).toDouble(),
    );
  }
}

class Statement {
  final Account account;
  final List<Order> orders;
  final double totalProfit;
  final int totalOrders;
  final int winningOrders;
  final int losingOrders;
  final double winRate;
  final double totalCommission;
  final double totalSwap;
  final double netProfit;
  final double averageProfit;
  final double averageLoss;
  final double profitFactor;

  Statement({
    required this.account,
    required this.orders,
    required this.totalProfit,
    required this.totalOrders,
    required this.winningOrders,
    required this.losingOrders,
    required this.winRate,
    required this.totalCommission,
    required this.totalSwap,
    required this.netProfit,
    required this.averageProfit,
    required this.averageLoss,
    required this.profitFactor,
  });

  factory Statement.calculate(Account account, List<Order> orders) {
    int winning = 0;
    int losing = 0;
    double totalProfit = 0;
    double totalCommission = 0;
    double totalSwap = 0;
    double totalWinningAmount = 0;
    double totalLosingAmount = 0;

    for (var order in orders) {
      totalProfit += order.profit;
      totalCommission += order.commission;
      totalSwap += order.swap;

      if (order.profit > 0) {
        winning++;
        totalWinningAmount += order.profit;
      } else if (order.profit < 0) {
        losing++;
        totalLosingAmount += order.profit.abs();
      }
    }

    int totalOrders = orders.length;
    double winRate = totalOrders > 0 ? (winning / totalOrders * 100) : 0;
    double netProfit = totalProfit + totalCommission + totalSwap;
    double averageProfit = winning > 0 ? totalWinningAmount / winning : 0;
    double averageLoss = losing > 0 ? totalLosingAmount / losing : 0;
    double profitFactor = totalLosingAmount > 0 ? totalWinningAmount / totalLosingAmount : 0;

    return Statement(
      account: account,
      orders: orders,
      totalProfit: totalProfit,
      totalOrders: totalOrders,
      winningOrders: winning,
      losingOrders: losing,
      winRate: winRate,
      totalCommission: totalCommission,
      totalSwap: totalSwap,
      netProfit: netProfit,
      averageProfit: averageProfit,
      averageLoss: averageLoss,
      profitFactor: profitFactor,
    );
  }
}

// ==================== سرویس TickerAll ====================

class TickerAllService {
  static const String baseUrl = 'https://api.tickerall.com/v1';
  final String apiKey;

  TickerAllService({required this.apiKey});

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $apiKey',
    'Content-Type': 'application/json',
  };

  // اضافه کردن حساب جدید به TickerAll
  Future<Account> addAccount({
    required String login,
    required String password,
    required String server,
    String platform = 'mt5',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/accounts'),
        headers: _headers,
        body: json.encode({
          'platform': platform,
          'login': login,
          'password': password,
          'server': server,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Account.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add account: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding account: $e');
    }
  }

  Future<List<Account>> getAccounts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/accounts'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Account.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load accounts: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching accounts: $e');
    }
  }

  Future<Account> getAccount(String accountId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/accounts/$accountId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return Account.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load account: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching account: $e');
    }
  }

  Future<List<Order>> getOrders(String accountId, {int limit = 100}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/accounts/$accountId/orders?limit=$limit'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Order.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching orders: $e');
    }
  }

  Future<Statement> getStatement(String accountId, {int limit = 100}) async {
    try {
      final account = await getAccount(accountId);
      final orders = await getOrders(accountId, limit: limit);
      return Statement.calculate(account, orders);
    } catch (e) {
      throw Exception('Error generating statement: $e');
    }
  }
}

// ==================== ویجت نمایش صورت‌حساب ====================

class StatementWidget extends StatelessWidget {
  final Statement statement;

  const StatementWidget({super.key, required this.statement});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📊 Account Statement',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statement.netProfit >= 0 ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Net: \$${statement.netProfit.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: statement.netProfit >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Account Name', statement.account.name),
            _buildInfoRow('Platform', statement.account.platform),
            _buildInfoRow('Balance', '\$${statement.account.balance.toStringAsFixed(2)}'),
            _buildInfoRow('Equity', '\$${statement.account.equity.toStringAsFixed(2)}'),
            const Divider(height: 24),
            Text(
              '📈 Trading Statistics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Total Orders', statement.totalOrders.toString()),
            _buildInfoRow('Winning Orders', statement.winningOrders.toString()),
            _buildInfoRow('Losing Orders', statement.losingOrders.toString()),
            _buildInfoRow('Win Rate', '${statement.winRate.toStringAsFixed(1)}%'),
            const Divider(height: 24),
            Text(
              '💰 Profit & Loss',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Total Profit', '\$${statement.totalProfit.toStringAsFixed(2)}'),
            _buildInfoRow('Commission', '\$${statement.totalCommission.toStringAsFixed(2)}'),
            _buildInfoRow('Swap', '\$${statement.totalSwap.toStringAsFixed(2)}'),
            _buildInfoRow('Net Profit', '\$${statement.netProfit.toStringAsFixed(2)}'),
            const Divider(height: 24),
            Text(
              '🎯 Advanced Metrics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Average Win', '\$${statement.averageProfit.toStringAsFixed(2)}'),
            _buildInfoRow('Average Loss', '\$${statement.averageLoss.toStringAsFixed(2)}'),
            _buildInfoRow('Profit Factor', statement.profitFactor.toStringAsFixed(2)),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () => _showOrdersDialog(context),
                icon: const Icon(Icons.list_alt),
                label: const Text('Show Order Details'),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showOrdersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Details'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: statement.orders.length,
            itemBuilder: (context, index) {
              final order = statement.orders[index];
              return ListTile(
                title: Text(order.symbol),
                subtitle: Text('${order.type} | Volume: ${order.volume}'),
                trailing: Text(
                  '\$${order.profit.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: order.profit >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// ==================== صفحه لاگین ====================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiKeyController = TextEditingController(
    text: 'cf_api_c298ce28e8986b3fd8473f9492e98c5963c11240e697467323af3442a9a28c8e',
  );
  final _loginController = TextEditingController(text: '5055543005');
  final _passwordController = TextEditingController(text: '!3LtYcKm');
  final _serverController = TextEditingController(text: 'MetaQuotes-Demo');

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final service = TickerAllService(apiKey: _apiKeyController.text.trim());

      // تلاش برای اضافه کردن حساب
      final account = await service.addAccount(
        login: _loginController.text.trim(),
        password: _passwordController.text.trim(),
        server: _serverController.text.trim(),
      );

      // دریافت صورت‌حساب
      final statement = await service.getStatement(account.id);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StatementScreen(statement: statement),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔐 Login to MT5'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'MetaTrader 5 Login',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your MT5 account credentials',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // کلید API
              TextFormField(
                controller: _apiKeyController,
                decoration: const InputDecoration(
                  labelText: 'TickerAll API Key',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.key),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter API Key';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Login
              TextFormField(
                controller: _loginController,
                decoration: const InputDecoration(
                  labelText: 'Login',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Login';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Server
              TextFormField(
                controller: _serverController,
                decoration: const InputDecoration(
                  labelText: 'Server',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.dns),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Server';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // خطا
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade700),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // دکمه لاگین
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    '🔓 Login',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== صفحه نمایش صورت‌حساب ====================

class StatementScreen extends StatelessWidget {
  final Statement statement;

  const StatementScreen({super.key, required this.statement});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Account Statement'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: StatementWidget(statement: statement),
      ),
    );
  }
}

// ==================== اجرای اصلی ====================

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MT5 Statement',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}