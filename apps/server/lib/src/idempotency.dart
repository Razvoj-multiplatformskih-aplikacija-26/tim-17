import 'package:api_contract/api_contract.dart';
import 'package:hashlib/hashlib.dart';
import 'package:postgres/postgres.dart' hide Session;
import 'package:postgres/postgres.dart' as postgres show Session;
import 'package:relic/relic.dart';
import 'package:use_cases/use_cases.dart';

import 'http.dart';
import 'sessions.dart';

final class IdempotencyKeys {
  IdempotencyKeys(
    this._database, {
    required this.clock,
    this.keepFor = const Duration(hours: 24),
    this.abandonedAfter = const Duration(seconds: 60),
  });

  final postgres.Session _database;
  final Clock clock;
  final Duration keepFor;
  final Duration abandonedAfter;

  Handler once(Handler handler) => (Request request) async {
    final key = request.headers[ApiHeaders.idempotencyKey]?.firstOrNull;
    if (key == null) return handler(request);
    if (key.isEmpty || key.length > 255) return badRequest('Idempotency-Key has 1 to 255 characters');
    final body = await request.readAsString(maxLength: maxBodyBytes);
    final fingerprint = sha256.string('${request.method.value} ${request.url.path}\n$body').hex();
    final user = currentSession.get(request).user.id.value;
    final now = clock.now();
    await _database.execute(
      Sql.named('DELETE FROM idempotency_keys WHERE created_at < @before'),
      parameters: {'before': now.subtract(keepFor)},
    );
    final claimed = await _database.execute(
      Sql.named('''
        INSERT INTO idempotency_keys AS saved (user_id, key, fingerprint, created_at)
        VALUES (@user, @key, @fingerprint, @now)
        ON CONFLICT (user_id, key) DO UPDATE SET created_at = @now
          WHERE saved.status IS NULL AND saved.fingerprint = @fingerprint AND saved.created_at < @abandoned
      '''),
      parameters: {
        'user': user,
        'key': key,
        'fingerprint': fingerprint,
        'now': now,
        'abandoned': now.subtract(abandonedAfter),
      },
    );
    if (claimed.affectedRows == 0) return _earlier(user, key, fingerprint);
    try {
      final rewound = request.copyWith(body: Body.fromString(body, mimeType: request.mimeType));
      final result = await handler(rewound);
      if (result is! Response) {
        await _forget(user, key);
        return result;
      }
      final text = await result.readAsString();
      if (result.statusCode >= 500) {
        await _forget(user, key);
      } else {
        await _database.execute(
          Sql.named(
            'UPDATE idempotency_keys SET status = @status, media_type = @type, body = @body '
            'WHERE user_id = @user AND key = @key',
          ),
          parameters: {
            'status': result.statusCode,
            'type': result.mimeType?.toHeaderValue(),
            'body': text,
            'user': user,
            'key': key,
          },
        );
      }
      return result.copyWith(body: Body.fromString(text, mimeType: result.mimeType));
    } catch (_) {
      await _forget(user, key);
      rethrow;
    }
  };

  Future<Response> _earlier(String user, String key, String fingerprint) async {
    final rows = await _database.execute(
      Sql.named(
        'SELECT fingerprint, status, media_type, body FROM idempotency_keys WHERE user_id = @user AND key = @key',
      ),
      parameters: {'user': user, 'key': key},
    );
    final [saved, status, type, body] = rows.single;
    if (saved != fingerprint) return problemResponse(keyReused);
    if (status is! int || body is! String) return problemResponse(keyInUse);
    return Response(
      status,
      body: Body.fromString(body, mimeType: type is String ? MimeType.parse(type) : null),
      headers: Headers.build((headers) => headers[ApiHeaders.idempotentReplayed] = ['true']),
    );
  }

  Future<void> _forget(String user, String key) => _database.execute(
    Sql.named('DELETE FROM idempotency_keys WHERE user_id = @user AND key = @key'),
    parameters: {'user': user, 'key': key},
  );
}

const keyReused = ProblemDto(
  status: 422,
  code: ErrorCodes.idempotencyKeyReused,
  title: 'Idempotency-Key was used for another request',
);

const keyInUse = ProblemDto(
  status: 409,
  code: ErrorCodes.idempotencyKeyInUse,
  title: 'A request with this Idempotency-Key is still running',
);
