import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:js' as js;
import 'package:adminlinks/admin/auth_login.dart';
import 'package:adminlinks/admin/dashboard.dart';
import 'package:adminlinks/admin/service/offline.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:dio/dio.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class AppwriteService {
  // ============================================================
  // 🔑 دسترسی به Supabase Client
  // ============================================================
  static SupabaseClient get _client => Supabase.instance.client;

  // ============================================================
  // 🔑 Getters
  // ============================================================
  static String get userId => SharedPrefManager.userId;

  static String get userEmail => SharedPrefManager.userEmail;

  static String get userFullName => SharedPrefManager.userFullName;

  static String get userBrandName => SharedPrefManager.userBrandName;

  static String get userPhone => SharedPrefManager.userPhone;

  static String get userPathUrl => SharedPrefManager.userPathUrl;

  static String get userLogoUrl => SharedPrefManager.userLogoUrl;

  static String get userBio => SharedPrefManager.userBio;

  static String get userDomainUrl => SharedPrefManager.userDomainUrl;

  static String get userFont => SharedPrefManager.userFont;

  static List<String> get userPageType => SharedPrefManager.userPageType;

  static int get userVisit => SharedPrefManager.userVisit;

  static bool get userChangeLogoColor => SharedPrefManager.userChangeLogoColor;

  static bool get userSaveContact => SharedPrefManager.userSaveContact;

  static bool get userViewPhoneNumber => SharedPrefManager.userViewPhoneNumber;

  static String get userExpireDate => SharedPrefManager.userExpireDate;

  static String get documentId => SharedPrefManager.documentId;

  static bool get isLoggedIn => SharedPrefManager.isLoggedIn;
  // ============================================================
  // 🎨 بنرها (Banners)
  // ============================================================
  static Future<List<Map<String, dynamic>>> getBanners(String profileId) async {
    try {
      final response = await _client
          .from('banners')
          .select()
          .eq('profiles_id', profileId)
          .order('sort_order', ascending: true)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting banners: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createBanner({
    required String profileId,
    required String imageUrl,
    String? linkUrl,
    int sortOrder = 0,
    int isActive = 1,
  }) async {
    try {
      return await _client
          .from('banners')
          .insert({
            'profiles_id': profileId,
            'image_url': imageUrl,
            'link_url': linkUrl ?? '',
            'sort_order': sortOrder,
            'is_active': isActive,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating banner: $e');
      return null;
    }
  }

  static Future<bool> updateBanner({
    required String documentId,
    required String imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'image_url': imageUrl};
      if (linkUrl != null) data['link_url'] = linkUrl;
      if (sortOrder != null) data['sort_order'] = sortOrder;
      if (isActive != null) data['is_active'] = isActive;

      await _client.from('banners').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating banner: $e');
      return false;
    }
  }

  static Future<bool> deleteBanner(String documentId) async {
    try {
      await _client.from('banners').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting banner: $e');
      return false;
    }
  }

  // ============================================================
  // 📜 مجوزها (Certificates)
  // ============================================================
  static Future<List<Map<String, dynamic>>> getCertificates(
    String profileId,
  ) async {
    try {
      final response = await _client
          .from('certificates')
          .select()
          .eq('profiles_id', profileId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting certificates: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createCertificate({
    required String profileId,
    required String imageUrl,
    required String nameFa,
    String? linkUrl,
    int isActive = 1,
  }) async {
    try {
      return await _client
          .from('certificates')
          .insert({
            'profiles_id': profileId,
            'image_url': imageUrl,
            'name_fa': nameFa,
            'link_url': linkUrl ?? '',
            'is_active': isActive,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating certificate: $e');
      return null;
    }
  }

  static Future<bool> updateCertificate({
    required String documentId,
    required String imageUrl,
    required String nameFa,
    String? linkUrl,
    int? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'image_url': imageUrl, 'name_fa': nameFa};
      if (linkUrl != null) data['link_url'] = linkUrl;
      if (isActive != null) data['is_active'] = isActive;

      await _client.from('certificates').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating certificate: $e');
      return false;
    }
  }

  static Future<bool> deleteCertificate(String documentId) async {
    try {
      await _client.from('certificates').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting certificate: $e');
      return false;
    }
  }
  // ============================================================
  // 🆕 AUTH (اضافه شده)
  // ============================================================

  /// لاگین با ایمیل و رمز
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// خروج
  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ============================================================
  // 🆕 getApiBucket (alias برای getApiBucketByProfileId)
  // ============================================================
  static Future<Map<String, dynamic>?> getApiBucket(String profileId) async {
    return await getApiBucketByProfileId(profileId);
  }

  // ============================================================
  // 🗄️ Ticket State
  // ============================================================
  static Map<String, String> _ticketStates = {};

  static String getTicketState(String profileId, String requestedType) {
    final key = '$profileId:$requestedType';
    return _ticketStates[key] ?? 'idle';
  }

  static void setTicketState(
    String profileId,
    String requestedType,
    String state,
  ) {
    final key = '$profileId:$requestedType';
    _ticketStates[key] = state;
    print('📌 Ticket state updated: $key -> $state');
  }

  // ============================================================
  // 🗑️ پاک کردن جلسه
  // ============================================================
  static Future<void> clearSession() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      print('❌ SignOut error: $e');
    }
    await SharedPrefManager.clearAll();
  }

  static Future<Map<String, dynamic>?> findUserByPathUrl(String pathUrl) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('path_url', pathUrl)
          .maybeSingle();

      if (response == null) return null;

      // ✅ تبدیل به فرمت قدیمی
      return {
        'id': response['id']?.toString() ?? '',
        'document_id': response['id']?.toString() ?? '', // ← alias
        'user_id': response['user_id']?.toString() ?? '',
        'fullname': response['fullname']?.toString() ?? '',
        'brand_name': response['brand_name']?.toString() ?? '',
        'bio': response['bio']?.toString() ?? '',
        'path_url': response['path_url']?.toString() ?? '',
        'phone': response['phone']?.toString() ?? '',
        'logo_url': response['logo_url']?.toString() ?? '',
        'domain_url': response['domain_url']?.toString() ?? '',
        'expire_date': response['expire_date']?.toString() ?? '',
        'visit': response['visit'] is int
            ? response['visit']
            : int.tryParse(response['visit']?.toString() ?? '0') ?? 0,
        'change_logo_color': response['change_logo_color'] == true,
        'save_contact': response['save_contact'] == true,
        'view_phone_number': response['view_phone_number'] == true,
        'page_type': response['page_type']?.toString() ?? '',
        'fonts': response['fonts']?.toString() ?? 'vazir',
        'created_at': response['created_at']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ Error finding user: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getMyProfile() async {
    try {
      final currentUserId = _client.auth.currentUser?.id;
      if (currentUserId == null) return null;

      final response = await _client
          .from('profiles')
          .select()
          .eq('user_id', currentUserId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ Error getting my profile: $e');
      return null;
    }
  }

  // ============================================================
  // 👤 به‌روزرسانی کاربر
  // ============================================================
  static Future<bool> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  }) async {
    try {
      final data = <String, dynamic>{
        'fullname': fullname,
        'brand_name': brandName,
        'phone': phone,
        'path_url': pathUrl,
      };

      if (bio != null) data['bio'] = bio;
      if (logoUrl != null) data['logo_url'] = logoUrl;
      if (domainUrl != null) data['domain_url'] = domainUrl;
      if (font != null) data['fonts'] = font;
      if (pageType != null) data['page_type'] = pageType.join(',');
      if (changeLogoColor != null) data['change_logo_color'] = changeLogoColor;
      if (saveContact != null) data['save_contact'] = saveContact;
      if (viewPhoneNumber != null) data['view_phone_number'] = viewPhoneNumber;
      if (expireDate != null) data['expire_date'] = expireDate;

      await _client.from('profiles').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating user: $e');
      return false;
    }
  }

  static Future<bool> updateUserLogo({
    required String documentId,
    required String logoUrl,
  }) async {
    try {
      await _client
          .from('profiles')
          .update({'logo_url': logoUrl})
          .eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating user logo: $e');
      return false;
    }
  }

  // ============================================================
  // 🔗 لینک‌های پروفایل
  // ============================================================
  static Future<List<Map<String, dynamic>>> getProfileLinks(
    String profileId,
  ) async {
    try {
      final response = await _client
          .from('profile_links')
          .select()
          .eq('profiles_id', profileId)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting profile links: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    try {
      return await _client
          .from('profile_links')
          .insert({
            'profiles_id': profileId,
            'icon_url': iconUrl,
            'name_fa': nameFa,
            'link_url': linkUrl,
            'type': type,
            'visit': 0,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating profile link: $e');
      return null;
    }
  }

  static Future<bool> updateProfileLink({
    required String documentId,
    required String nameFa,
    required String linkUrl,
    String? iconUrl,
  }) async {
    try {
      final data = <String, dynamic>{'name_fa': nameFa, 'link_url': linkUrl};
      if (iconUrl != null) data['icon_url'] = iconUrl;

      await _client.from('profile_links').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating profile link: $e');
      return false;
    }
  }

  static Future<bool> deleteProfileLink(String documentId) async {
    try {
      await _client.from('profile_links').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting profile link: $e');
      return false;
    }
  }

  // ============================================================
  // 💳 کارت‌های بانکی
  // ============================================================
  static Future<List<Map<String, dynamic>>> getBankCards(
    String profileId,
  ) async {
    try {
      final response = await _client
          .from('bank_cards')
          .select()
          .eq('profiles_id', profileId)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting bank cards: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    try {
      return await _client
          .from('bank_cards')
          .insert({
            'profiles_id': profileId,
            'card_number': cardNumber,
            'shaba_number': shabaNumber,
            'icon_url': iconUrl,
            'name_fa': nameFa,
            'fullname': fullname,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating bank card: $e');
      return null;
    }
  }

  static Future<bool> updateBankCard({
    required String documentId,
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  }) async {
    try {
      await _client
          .from('bank_cards')
          .update({
            'card_number': cardNumber,
            'shaba_number': shabaNumber,
            'fullname': fullname,
          })
          .eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating bank card: $e');
      return false;
    }
  }

  static Future<bool> deleteBankCard(String documentId) async {
    try {
      await _client.from('bank_cards').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting bank card: $e');
      return false;
    }
  }

  // ============================================================
  // 📚 کاتالوگ لینک‌ها
  // ============================================================
  static Future<List<Map<String, dynamic>>> getCategoriesByType(
    String type,
  ) async {
    try {
      final response = await _client
          .from('categories_link')
          .select()
          .eq('type', type);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting categories: $e');
      return [];
    }
  }

  // ============================================================
  // 📂 دسته‌بندی‌های پروفایل
  // ============================================================
  static Future<List<Map<String, dynamic>>> getProfileCategories({
    required String profileId,
    String? type,
  }) async {
    try {
      var query = _client
          .from('profile_categories')
          .select()
          .eq('profiles_id', profileId);

      if (type != null) {
        query = query.eq('type', type);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting profile categories: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  }) async {
    try {
      return await _client
          .from('profile_categories')
          .insert({
            'profiles_id': profileId,
            'name_fa': nameFa,
            'type': type,
            'is_active': isActive,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating profile category: $e');
      return null;
    }
  }

  static Future<bool> updateProfileCategory({
    required String documentId,
    required String nameFa,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'name_fa': nameFa};
      if (isActive != null) data['is_active'] = isActive;

      await _client
          .from('profile_categories')
          .update(data)
          .eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating profile category: $e');
      return false;
    }
  }

  static Future<bool> deleteProfileCategory(String documentId) async {
    try {
      await _client.from('profile_categories').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting profile category: $e');
      return false;
    }
  }

  // ============================================================
  // 📦 آیتم‌های دسته‌بندی
  // ============================================================
  static Future<List<Map<String, dynamic>>> getCategoryItems({
    required String profileCategoryId,
  }) async {
    try {
      final response = await _client
          .from('category_items')
          .select()
          .eq('profile_categories_id', profileCategoryId)
          .order('created_at', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting category items: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  }) async {
    try {
      return await _client
          .from('category_items')
          .insert({
            'profile_categories_id': profileCategoryId,
            'title': title,
            'description': description ?? '',
            'image_url': imageUrl ?? '',
            'price': price ?? '',
            'click_url': clickUrl ?? '',
            'is_active': isActive,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating category item: $e');
      return null;
    }
  }

  static Future<bool> updateCategoryItem({
    required String documentId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'title': title};
      if (description != null) data['description'] = description;
      if (imageUrl != null) data['image_url'] = imageUrl;
      if (price != null) data['price'] = price;
      if (clickUrl != null) data['click_url'] = clickUrl;
      if (isActive != null) data['is_active'] = isActive;

      await _client.from('category_items').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating category item: $e');
      return false;
    }
  }

  static Future<bool> deleteCategoryItem(String documentId) async {
    try {
      await _client.from('category_items').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting category item: $e');
      return false;
    }
  }

  // ============================================================
  // 🕐 ساعات کاری
  // ============================================================
  static Future<List<Map<String, dynamic>>> getWorkingHours(
    String profileId,
  ) async {
    try {
      final response = await _client
          .from('working_hours')
          .select()
          .eq('profiles_id', profileId)
          .order('day_of_week', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting working hours: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createWorkingHour({
    required String profileId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    bool isActive = true,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  }) async {
    try {
      final dayInt = int.tryParse(dayOfWeek) ?? 1;

      return await _client
          .from('working_hours')
          .insert({
            'profiles_id': profileId,
            'day_of_week': dayInt,
            'start_time': startTime,
            'end_time': endTime,
            'is_active': isActive ? 1 : 0,
            'lunch_break': lunchBreak,
            'break_duration': breakDuration,
            'slot_duration': slotDuration,
            'slot_gap': slotGap,
            'break_after_slots': breakAfterSlots,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating working hour: $e');
      return null;
    }
  }

  static Future<bool> updateWorkingHour({
    required String documentId,
    required String startTime,
    required String endTime,
    bool? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  }) async {
    try {
      final data = <String, dynamic>{
        'start_time': startTime,
        'end_time': endTime,
      };

      if (isActive != null) data['is_active'] = isActive ? 1 : 0;
      if (lunchBreak != null) data['lunch_break'] = lunchBreak;
      if (breakDuration != null) data['break_duration'] = breakDuration;
      if (slotDuration != null) data['slot_duration'] = slotDuration;
      if (slotGap != null) data['slot_gap'] = slotGap;
      if (breakAfterSlots != null) data['break_after_slots'] = breakAfterSlots;

      await _client.from('working_hours').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating working hour: $e');
      return false;
    }
  }

  static Future<bool> deleteWorkingHour(String documentId) async {
    try {
      await _client.from('working_hours').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting working hour: $e');
      return false;
    }
  }

  // ============================================================
  // 📅 نوبت‌ها
  // ============================================================
  static Future<List<Map<String, dynamic>>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _client
          .from('appointments')
          .select()
          .eq('profiles_id', profileId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting appointments: $e');
      return [];
    }
  }

  static Future<int> getAppointmentsCount(String profileId) async {
    try {
      final response = await _client
          .from('appointments')
          .select('id')
          .eq('profiles_id', profileId);

      return (response as List).length;
    } catch (e) {
      print('❌ Error getting appointments count: $e');
      return 0;
    }
  }

  static Future<bool> deleteAppointment(String documentId) async {
    try {
      await _client.from('appointments').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting appointment: $e');
      return false;
    }
  }

  static Future<bool> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  }) async {
    try {
      await _client
          .from('appointments')
          .update({
            'appointment_time_start': startTime,
            'appointment_time_end': endTime,
          })
          .eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating appointment time: $e');
      return false;
    }
  }

  static Future<bool> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (userFullname != null) data['user_fullname'] = userFullname;
      if (userPhone != null) data['user_phone'] = userPhone;
      if (appointmentDateOnly != null)
        data['appointment_date_only'] = appointmentDateOnly;
      if (appointmentTimeStart != null)
        data['appointment_time_start'] = appointmentTimeStart;
      if (appointmentTimeEnd != null)
        data['appointment_time_end'] = appointmentTimeEnd;
      if (serviceDuration != null) data['service_duration'] = serviceDuration;
      if (status != null) data['status'] = status;

      await _client.from('appointments').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating appointment: $e');
      return false;
    }
  }

  // ============================================================
  // 🎫 تیکت‌ها
  // ============================================================
  static Future<List<Map<String, dynamic>>> getTickets(String profileId) async {
    try {
      final response = await _client
          .from('tickets')
          .select()
          .eq('profiles_id', profileId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting tickets: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createTicket({
    required String profileId,
    required String fullname,
    required String phone,
    required String pathUrl,
    required String requestedType,
    required String message,
  }) async {
    try {
      return await _client
          .from('tickets')
          .insert({
            'profiles_id': profileId,
            'fullname': fullname,
            'phone': phone,
            'path_url': pathUrl,
            'requested_type': requestedType,
            'status': 'pending',
            'message': message,
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating ticket: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> createTicketWithState({
    required String profileId,
    required String fullname,
    required String phone,
    required String pathUrl,
    required String requestedType,
    required String message,
  }) async {
    final localState = getTicketState(profileId, requestedType);
    if (localState == 'pending') {
      print('⏳ Ticket already pending locally for $requestedType');
      return null;
    }

    final existingTicket = await getTicketStatus(profileId, requestedType);
    if (existingTicket != null) {
      final status = existingTicket['status'] ?? 'pending';
      setTicketState(profileId, requestedType, status);

      if (status == 'pending' || status == 'active') {
        print('⏳ Ticket already exists with status: $status');
        return existingTicket;
      }

      if (status == 'approved' || status == 'active') {
        print('❌ Ticket already $status, cannot create new one');
        return null;
      }
    }

    final newTicket = await createTicket(
      profileId: profileId,
      fullname: fullname,
      phone: phone,
      pathUrl: pathUrl,
      requestedType: requestedType,
      message: message,
    );

    if (newTicket != null) {
      setTicketState(profileId, requestedType, 'pending');
    }

    return newTicket;
  }

  // 🆕 متد قدیمی - با پارامتر id
  static Future<bool> updateTicketStatus({
    String? documentId,
    String? id,
    required String status,
  }) async {
    final targetId = documentId ?? id;
    if (targetId == null) {
      print('❌ No id provided');
      return false;
    }

    try {
      await _client
          .from('tickets')
          .update({'status': status})
          .eq('id', targetId);
      return true;
    } catch (e) {
      print('❌ Error updating ticket status: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getTicketStatus(
    String profileId,
    String requestedType,
  ) async {
    try {
      final response = await _client
          .from('tickets')
          .select()
          .eq('profiles_id', profileId)
          .eq('requested_type', requestedType)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        final status = response['status']?.toString() ?? 'pending';
        setTicketState(profileId, requestedType, status);
      }

      return response;
    } catch (e) {
      print('❌ Error getting ticket status: $e');
      return null;
    }
  }

  static Future<bool> hasPendingTicket(String profileId, String type) async {
    try {
      final response = await _client
          .from('tickets')
          .select()
          .eq('profiles_id', profileId)
          .eq('requested_type', type)
          .eq('status', 'pending')
          .limit(1);

      return (response as List).isNotEmpty;
    } catch (e) {
      print('❌ Error checking pending ticket: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getApiBucketByProfileId(
    String profileId,
  ) async {
    try {
      return await _client
          .from('api_bucket')
          .select()
          .eq('profiles_id', profileId)
          .maybeSingle();
    } catch (e) {
      print('❌ Error getting api_bucket: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> loadAndSaveApiBucket(
    String profileId,
  ) async {
    try {
      final apiBucket = await getApiBucketByProfileId(profileId);

      if (apiBucket != null) {
        await SharedPrefManager.saveArvanConfig(
          accessKey: apiBucket['accesskey']?.toString() ?? '',
          secretKey: apiBucket['secretkey']?.toString() ?? '',
          bucket: apiBucket['bucket']?.toString() ?? '',
          region: apiBucket['region']?.toString() ?? '',
          endpoint: apiBucket['endpoint']?.toString() ?? '',
          publicBaseUrl: apiBucket['publicurl']?.toString() ?? '',
          profileId: profileId,
          apiKeyPanel: apiBucket['apikeypanel']?.toString() ?? '',
        );

        print('✅ ApiBucket loaded and saved to SharedPreferences');
        return apiBucket;
      }

      print('⚠️ No api_bucket found for profile_id: $profileId');
      return null;
    } catch (e) {
      print('❌ Error loading api_bucket: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> createApiBucket({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String profileId,
    String? publicUrl,
    String? apiKeyPanel,
  }) async {
    try {
      return await _client
          .from('api_bucket')
          .insert({
            'profiles_id': profileId,
            'accesskey': accessKey,
            'secretkey': secretKey,
            'bucket': bucket,
            'region': region,
            'endpoint': endpoint,
            'publicurl': publicUrl ?? '',
            'apikeypanel': apiKeyPanel ?? '',
          })
          .select()
          .single();
    } catch (e) {
      print('❌ Error creating api_bucket: $e');
      return null;
    }
  }

  static Future<bool> updateApiBucket({
    required String documentId,
    String? accessKey,
    String? secretKey,
    String? bucket,
    String? region,
    String? endpoint,
    String? publicUrl,
    String? apiKeyPanel,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (accessKey != null) data['accesskey'] = accessKey;
      if (secretKey != null) data['secretkey'] = secretKey;
      if (bucket != null) data['bucket'] = bucket;
      if (region != null) data['region'] = region;
      if (endpoint != null) data['endpoint'] = endpoint;
      if (publicUrl != null) data['publicurl'] = publicUrl;
      if (apiKeyPanel != null) data['apikeypanel'] = apiKeyPanel;

      if (data.isEmpty) return true;

      await _client.from('api_bucket').update(data).eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating api_bucket: $e');
      return false;
    }
  }

  static Future<bool> deleteApiBucket(String documentId) async {
    try {
      await _client.from('api_bucket').delete().eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error deleting api_bucket: $e');
      return false;
    }
  }

  static Future<bool> hasApiBucket(String profileId) async {
    final apiBucket = await getApiBucketByProfileId(profileId);
    return apiBucket != null;
  }

  static Future<Map<String, dynamic>?> getSeoProfile(String profileId) async {
    try {
      final result = await _client
          .from('seo_profiles')
          .select()
          .eq('profiles_id', profileId)
          .maybeSingle();

      if (result == null) return null;

      // ✅ تبدیل snake_case به camelCase
      return {
        'id': result['id']?.toString() ?? '',
        'profiles_id': result['profiles_id']?.toString() ?? '',
        'displayName': result['displayname']?.toString() ?? '',
        'brandName': result['brandname']?.toString() ?? '',
        'jobTitle': result['jobtitle']?.toString() ?? '',
        'description': result['description']?.toString() ?? '',
        'location': result['location']?.toString() ?? '',
        'profileUrl': result['profileurl']?.toString() ?? '',
        'seoTitle': result['seotitle']?.toString() ?? '',
        'seoDescription': result['seodescription']?.toString() ?? '',
        'canonicalUrl': result['canonicalurl']?.toString() ?? '',
        'alternateNames': result['alternatenames'], // ← jsonb
        'searchTerms': result['searchterms'], // ← jsonb
        'knowsAbout': result['knowsabout'], // ← jsonb
        'launcherIcon': result['launchericon']?.toString() ?? '',
        'splashLogoLight': result['splashlogolight']?.toString() ?? '',
        'splashLogoDark': result['splashlogodark']?.toString() ?? '',
        'pwaEnabled': result['pwaenabled'] ?? true,
        'googleVerificationUrl':
            result['google_verification_url']?.toString() ?? '',
        'robotsUrl': result['robots_url']?.toString() ?? '',
        'sitemapUrl': result['sitemap_url']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ Error getting seo profile: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> createSeoProfile({
    required String profileId,
    Map<String, dynamic> data = const {},
  }) async {
    try {
      // ✅ تبدیل camelCase به snake_case
      final Map<String, dynamic> convertedData = {'profiles_id': profileId};

      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;

        switch (key) {
          case 'displayName':
            convertedData['displayname'] = value;
            break;
          case 'brandName':
            convertedData['brandname'] = value;
            break;
          case 'jobTitle':
            convertedData['jobtitle'] = value;
            break;
          case 'profileUrl':
            convertedData['profileurl'] = value;
            break;
          case 'seoTitle':
            convertedData['seotitle'] = value;
            break;
          case 'seoDescription':
            convertedData['seodescription'] = value;
            break;
          case 'canonicalUrl':
            convertedData['canonicalurl'] = value;
            break;
          case 'alternateNames':
            convertedData['alternatenames'] = value;
            break;
          case 'searchTerms':
            convertedData['searchterms'] = value;
            break;
          case 'knowsAbout':
            convertedData['knowsabout'] = value;
            break;
          case 'launcherIcon':
            convertedData['launchericon'] = value;
            break;
          case 'splashLogoLight':
            convertedData['splashlogolight'] = value;
            break;
          case 'splashLogoDark':
            convertedData['splashlogodark'] = value;
            break;
          case 'pwaEnabled':
            convertedData['pwaenabled'] = value;
            break;
          case 'googleVerificationUrl':
            convertedData['google_verification_url'] = value;
            break;
          case 'robotsUrl':
            convertedData['robots_url'] = value;
            break;
          case 'sitemapUrl':
            convertedData['sitemap_url'] = value;
            break;
          default:
            convertedData[key] = value;
        }
      }

      final result = await _client
          .from('seo_profiles')
          .insert(convertedData)
          .select()
          .single();

      return result;
    } catch (e) {
      print('❌ Error creating seo profile: $e');
      return null;
    }
  }

  static Future<bool> updateSeoProfile({
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      // ✅ تبدیل camelCase به snake_case
      final Map<String, dynamic> convertedData = {};

      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;

        switch (key) {
          case 'displayName':
            convertedData['displayname'] = value;
            break;
          case 'brandName':
            convertedData['brandname'] = value;
            break;
          case 'jobTitle':
            convertedData['jobtitle'] = value;
            break;
          case 'profileUrl':
            convertedData['profileurl'] = value;
            break;
          case 'seoTitle':
            convertedData['seotitle'] = value;
            break;
          case 'seoDescription':
            convertedData['seodescription'] = value;
            break;
          case 'canonicalUrl':
            convertedData['canonicalurl'] = value;
            break;
          case 'alternateNames':
            convertedData['alternatenames'] = value;
            break;
          case 'searchTerms':
            convertedData['searchterms'] = value;
            break;
          case 'knowsAbout':
            convertedData['knowsabout'] = value;
            break;
          case 'launcherIcon':
            convertedData['launchericon'] = value;
            break;
          case 'splashLogoLight':
            convertedData['splashlogolight'] = value;
            break;
          case 'splashLogoDark':
            convertedData['splashlogodark'] = value;
            break;
          case 'pwaEnabled':
            convertedData['pwaenabled'] = value;
            break;
          case 'googleVerificationUrl':
            convertedData['google_verification_url'] = value;
            break;
          case 'robotsUrl':
            convertedData['robots_url'] = value;
            break;
          case 'sitemapUrl':
            convertedData['sitemap_url'] = value;
            break;
          default:
            convertedData[key] = value;
        }
      }

      await _client
          .from('seo_profiles')
          .update(convertedData)
          .eq('id', documentId);
      return true;
    } catch (e) {
      print('❌ Error updating seo profile: $e');
      return false;
    }
  }

  // ============================================================
  // 🖼️ آپلود فایل در Supabase Storage (ریشه باکت images)
  // ============================================================
  static const String _storageBucket = 'images';

  static Future<Map<String, dynamic>?> uploadProfileImage({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      // نام یکتا بدون پوشه
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final path = '$timestamp-$safeName'; // ← فقط نام فایل، بدون folder

      print(
        '🚀 [UPLOAD] bucket=$_storageBucket  path=$path  size=${bytes.length}',
      );

      await _client.storage
          .from(_storageBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: false),
          );

      final publicUrl = _client.storage.from(_storageBucket).getPublicUrl(path);

      print('✅ [UPLOAD] success: $publicUrl');

      return {'fileId': path, 'fileUrl': publicUrl, 'path': path};
    } on StorageException catch (e) {
      print(
        '❌ [UPLOAD] StorageException: ${e.message} | status=${e.statusCode}',
      );
      return null;
    } catch (e) {
      print('❌ [UPLOAD] error: $e');
      return null;
    }
  }

  static Future<bool> deleteProfileImage(String fileIdOrUrl) async {
    try {
      final path = extractFileIdFromUrl(fileIdOrUrl) ?? fileIdOrUrl;
      await _client.storage.from(_storageBucket).remove([path]);
      print('✅ File deleted: $path');
      return true;
    } catch (e) {
      print('❌ Error deleting file: $e');
      return false;
    }
  }

  /// استخراج path از URL عمومی Supabase Storage
  /// مثال:
  /// https://xxx.supabase.co/storage/v1/object/public/images/profile_images/123-a.png
  /// → profile_images/123-a.png
  static String? extractFileIdFromUrl(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);

      // مسیرهای استاندارد Supabase Storage
      const publicPrefix = '/storage/v1/object/public/';
      const signPrefix = '/storage/v1/object/sign/';

      if (uri.path.contains(publicPrefix)) {
        final after = uri.path.split(publicPrefix).last;
        // after = "images/profile_images/123-a.png"
        final parts = after.split('/');
        if (parts.length > 1) {
          // حذف نام باکت و برگرداندن بقیه مسیر
          return parts.sublist(1).join('/');
        }
      }

      if (uri.path.contains(signPrefix)) {
        final after = uri.path.split(signPrefix).last;
        final parts = after.split('/');
        if (parts.length > 1) {
          return parts.sublist(1).join('/');
        }
      }

      // اگر path خام داده شده بود
      return uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
    } catch (e) {
      print('❌ extractFileIdFromUrl error: $e');
      return null;
    }
  }

  /// (اختیاری) گرفتن URL امضا شده برای فایل‌های private
  static Future<String?> getFileViewUrl({
    required String bucketId,
    required String fileId,
  }) async {
    try {
      return await _client.storage
          .from(bucketId)
          .createSignedUrl(fileId, 60 * 60); // ۱ ساعت
    } catch (e) {
      print('❌ getFileViewUrl error: $e');
      return null;
    }
  }

  // ============================================================
  // 💾 ذخیره جلسه کاربر
  // ============================================================
  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
    List<String> pageType = const [],
    int visit = 0,
    bool changeLogoColor = false,
    bool saveContact = false,
    bool viewPhoneNumber = false,
    String expireDate = '',
  }) async {
    await SharedPrefManager.saveUserSession(
      userId: userId,
      email: email,
      fullName: fullName,
      phone: phone,
      pathUrl: pathUrl,
      documentId: documentId,
      brandName: brandName,
      logoUrl: logoUrl,
      bio: bio,
      domainUrl: domainUrl,
      font: font,
      pageType: pageType,
      visit: visit,
      changeLogoColor: changeLogoColor,
      saveContact: saveContact,
      viewPhoneNumber: viewPhoneNumber,
      expireDate: expireDate,
    );
  }

  static Future<void> clearAllSession() async {
    await SharedPrefManager.clearAll();
  }

  static List<String> _convertToStringList(dynamic value) {
    if (value == null) return [];
    if (value is List<String>) return value;
    if (value is List<dynamic>) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }
}
