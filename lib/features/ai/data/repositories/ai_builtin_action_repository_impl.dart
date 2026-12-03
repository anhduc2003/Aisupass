import 'package:Aisupass/core/network/api_exception.dart';
import 'package:Aisupass/features/ai/data/datasources/ai_builtin_action_datasource.dart';
import 'package:Aisupass/features/ai/domain/repositories/ai_builtin_action_repository.dart';

/// 内置面板的写入仓储实现。
class AiBuiltinActionRepositoryImpl implements AiBuiltinActionRepository {
  const AiBuiltinActionRepositoryImpl({required this._datasource});

  final AiBuiltinActionDatasource _datasource;

  @override
  Future<String> createKey({
    required String token,
    required String name,
    required int groupId,
  }) async {
    final String key = await _datasource.createKey(
      token: token,
      name: name,
      groupId: groupId,
    );
    if (key.isEmpty) {
      throw const ApiException('API không trả về khóa');
    }
    return key;
  }

  @override
  Future<void> redeemCode({required String token, required String code}) async {
    final String trimmed = code.trim();
    if (trimmed.isEmpty) {
      throw const ApiException('Mã đổi thưởng không được để trống');
    }
    await _datasource.redeemCode(token: token, code: trimmed);
  }

  @override
  Future<void> updateKeyGroup({
    required String token,
    required int keyId,
    required int groupId,
  }) async {
    if (keyId <= 0) {
      throw const ApiException('Không tìm thấy khóa này, không đổi được nhóm');
    }
    if (groupId <= 0) {
      throw const ApiException('Nhóm không hợp lệ, không đổi được');
    }
    await _datasource.updateKeyGroup(
      token: token,
      keyId: keyId,
      groupId: groupId,
    );
  }
}
