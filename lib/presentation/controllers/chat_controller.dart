import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/message_model.dart';
import 'auth_controller.dart';

class ChatController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final AuthController _authController = Get.find<AuthController>();

  var messages = <MessageModel>[].obs;
  var isLoading = false.obs;

  Future<void> fetchMessages(String otherUserId) async {
    final myId = _authController.user.value?.id;
    if (myId == null) return;

    isLoading.value = true;
    try {
      final response = await _supabase
          .from('messages')
          .select()
          .or('and(sender_id.eq.$myId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$myId)')
          .order('created_at', ascending: true);

      final List<dynamic> data = response;
      messages.assignAll(data.map((json) => MessageModel.fromJson(json)).toList());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage(String receiverId, String text) async {
    final myId = _authController.user.value?.id;
    if (myId == null || text.trim().isEmpty) return;

    final newMessage = {
      'sender_id': myId,
      'receiver_id': receiverId,
      'content': text.trim(),
    };

    try {
      await _supabase.from('messages').insert(newMessage);
      await fetchMessages(receiverId); // Refresh
    } catch (e) {
      Get.snackbar('Error', 'Fariintu ma gudbin: $e');
    }
  }
}
