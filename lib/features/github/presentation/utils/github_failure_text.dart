import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/presentation/utils/github_format.dart';
import 'package:Aisupass/l10n/app_localizations.dart';

/// 把任意异常转成可展示的本地化文案。
String githubFailureText(AppLocalizations l10n, Object error) {
  if (error is! GithubException) {
    return l10n.githubErrorUnknown('$error');
  }

  return switch (error.failure) {
    GithubFailure.unauthorized => l10n.githubErrorUnauthorized,
    GithubFailure.forbidden => l10n.githubErrorForbidden,
    GithubFailure.notFound => l10n.githubErrorNotFound,
    GithubFailure.rateLimited =>
      error.resetAt == null
          ? l10n.githubErrorRateLimited
          : l10n.githubErrorRateLimitedUntil(formatGithubClock(error.resetAt!)),
    GithubFailure.conflict => l10n.githubErrorConflict,
    GithubFailure.validation => l10n.githubErrorValidation(
      _validationReason(l10n, error),
    ),
    GithubFailure.tooLarge => l10n.githubErrorTooLarge,
    GithubFailure.network => l10n.githubErrorNetwork,
    GithubFailure.invalidResponse => l10n.githubErrorInvalidResponse,
    GithubFailure.unknown => l10n.githubErrorUnknown(
      error.message.isEmpty ? error.failure.name : error.message,
    ),
  };
}

String _validationReason(AppLocalizations l10n, GithubException error) {
  if (error.details.isNotEmpty) return error.details.join('; ');
  if (error.message.isNotEmpty && error.message != 'Validation Failed') {
    return error.message;
  }
  return l10n.githubErrorUnknown(error.failure.name);
}
