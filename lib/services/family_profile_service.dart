import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/profile/data/family_profile_models.dart';
import 'auth_service.dart';

class FamilyProfileService {
  final SupabaseClient _client;

  FamilyProfileService(this._client);

  Future<List<SeniorProfileModel>> fetchSeniorProfiles(String familyId) async {
    try {
      final rows = await _client
          .from('senior_profiles')
          .select()
          .eq('family_id', familyId)
          .order('created_at', ascending: false);
      return (rows as List)
          .map((e) => SeniorProfileModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> upsertSeniorProfile({
    String? id,
    required String familyId,
    required String fullName,
    required int age,
    String? phone,
    String? address,
    String? specialPreferences,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) async {
    try {
      final payload = <String, dynamic>{
        'family_id': familyId,
        'full_name': fullName.trim(),
        'age': age,
        'phone': phone?.trim().isNotEmpty == true ? phone!.trim() : null,
        'address': address?.trim().isNotEmpty == true ? address!.trim() : null,
        'special_preferences': specialPreferences?.trim().isNotEmpty == true
            ? specialPreferences!.trim()
            : null,
        'emergency_contact_name':
            emergencyContactName?.trim().isNotEmpty == true
            ? emergencyContactName!.trim()
            : null,
        'emergency_contact_phone':
            emergencyContactPhone?.trim().isNotEmpty == true
            ? emergencyContactPhone!.trim()
            : null,
      };
      if (id != null) {
        await _client.from('senior_profiles').update(payload).eq('id', id);
      } else {
        await _client.from('senior_profiles').insert(payload);
      }
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to save senior citizen profile.';
    }
  }

  Future<void> deleteSeniorProfile(String id) async {
    await _client.from('senior_profiles').delete().eq('id', id);
  }

  Future<List<AddressModel>> fetchAddresses(String userId) async {
    try {
      final rows = await _client
          .from('addresses')
          .select()
          .eq('user_id', userId)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);
      return (rows as List)
          .map((e) => AddressModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addAddress({
    required String userId,
    required String label,
    required String addressLine,
    String? city,
    String? pincode,
    bool isDefault = false,
  }) async {
    try {
      if (isDefault) {
        await _client
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', userId);
      }
      await _client.from('addresses').insert({
        'user_id': userId,
        'label': label.trim(),
        'address_line': addressLine.trim(),
        'city': city?.trim().isNotEmpty == true ? city!.trim() : null,
        'pincode': pincode?.trim().isNotEmpty == true ? pincode!.trim() : null,
        'is_default': isDefault,
      });
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to save address.';
    }
  }

  Future<void> deleteAddress(String id) async {
    await _client.from('addresses').delete().eq('id', id);
  }

  Future<String> uploadProfileAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.length > 5 * 1024 * 1024) {
      throw 'Image exceeds 5MB limit.';
    }
    final ext = fileName.split('.').last.toLowerCase();
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage
        .from('profile-images')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('profile-images').getPublicUrl(path);
  }

  Future<List<ComplaintModel>> fetchMyComplaints(String userId) async {
    try {
      final rows = await _client
          .from('complaints')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (rows as List)
          .map((e) => ComplaintModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> submitComplaint({
    required String subject,
    required String description,
    String? bookingId,
  }) async {
    try {
      await _client.rpc(
        'submit_complaint',
        params: {
          'p_subject': subject.trim(),
          'p_description': description.trim(),
          'p_booking_id': bookingId,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to submit support ticket.';
    }
  }
}

final familyProfileServiceProvider = Provider<FamilyProfileService>((ref) {
  return FamilyProfileService(Supabase.instance.client);
});

final seniorProfilesProvider = FutureProvider<List<SeniorProfileModel>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(familyProfileServiceProvider).fetchSeniorProfiles(user.id);
});

final userAddressesProvider = FutureProvider<List<AddressModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(familyProfileServiceProvider).fetchAddresses(user.id);
});

final myComplaintsProvider = FutureProvider<List<ComplaintModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(familyProfileServiceProvider).fetchMyComplaints(user.id);
});
