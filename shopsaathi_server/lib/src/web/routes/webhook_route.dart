import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import '../../endpoints/shop_endpoint.dart';

class MakeWebhookRoute extends Route {
  @override
  Future<Response> handleCall(Session session, Request request) async {
    try {
      // 1. Read incoming JSON body from Make.com
      final rawBody = await request.readAsString();
      if (rawBody.trim().isEmpty) {
        return Response.badRequest(
          body: Body.fromString(
            jsonEncode({'ok': false, 'error': 'Empty request body'}),
            mimeType: MimeType.json,
          ),
        );
      }

      final payload = jsonDecode(rawBody) as Map<String, dynamic>;
      final prompt = (payload['prompt'] ?? payload['message'] ?? '').toString().trim();

      if (prompt.isEmpty) {
        return Response.badRequest(
          body: Body.fromString(
            jsonEncode({'ok': false, 'error': 'Missing "prompt" or "message" field'}),
            mimeType: MimeType.json,
          ),
        );
      }

      // 2. Run all 20 workflows via your existing ShopEndpoint
      final shopEndpoint = ShopEndpoint();
      final aiMessage = await shopEndpoint.processPrompt(session, prompt);

      // 3. Return clean JSON back to Make.com so it can reply on WhatsApp
      return Response.ok(
        body: Body.fromString(
          jsonEncode({
            'ok': true,
            'intent': aiMessage.intent,
            'reply': aiMessage.messageText,
            'needsClarification': aiMessage.needsClarification,
          }),
          mimeType: MimeType.json,
        ),
      );
    } catch (e) {
      return Response.internalServerError(
        body: Body.fromString(
          jsonEncode({'ok': false, 'error': e.toString()}),
          mimeType: MimeType.json,
        ),
      );
    }
  }
}