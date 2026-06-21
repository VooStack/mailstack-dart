import '../json_utils.dart';
import 'enums.dart';

/// A full email template (document + generated MJML/HTML).
///
/// The builder [document] and [variables] are represented as raw JSON maps —
/// the block document is a deeply-nested, open schema usually produced by the
/// dashboard builder.
class Template {
  final String id;
  final String name;
  final String? slug;
  final TemplateStatus status;
  final int version;
  final Map<String, dynamic>? document;
  final String? mjmlSource;
  final String? compiledHtml;
  final Map<String, dynamic>? variables;
  final DateTime createdAt;
  final DateTime? modifiedAt;

  const Template({
    required this.id,
    required this.name,
    required this.status,
    required this.version,
    required this.createdAt,
    this.slug,
    this.document,
    this.mjmlSource,
    this.compiledHtml,
    this.variables,
    this.modifiedAt,
  });

  factory Template.fromJson(Map<String, dynamic> json) => Template(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String?,
        status: TemplateStatus.fromInt(json['status'] as int),
        version: json['version'] as int,
        document: json['document'] as Map<String, dynamic>?,
        mjmlSource: json['mjmlSource'] as String?,
        compiledHtml: json['compiledHtml'] as String?,
        variables: json['variables'] as Map<String, dynamic>?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        modifiedAt: parseDateTime(json['modifiedAt']),
      );
}

/// Lightweight list-item shape returned by `templates.list()`.
class TemplateSummary {
  final String id;
  final String name;
  final String? slug;
  final TemplateStatus status;
  final int version;
  final DateTime createdAt;
  final DateTime? modifiedAt;

  const TemplateSummary({
    required this.id,
    required this.name,
    required this.status,
    required this.version,
    required this.createdAt,
    this.slug,
    this.modifiedAt,
  });

  factory TemplateSummary.fromJson(Map<String, dynamic> json) =>
      TemplateSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String?,
        status: TemplateStatus.fromInt(json['status'] as int),
        version: json['version'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        modifiedAt: parseDateTime(json['modifiedAt']),
      );
}

/// Creates a Draft template. [document] is the canonical builder document JSON.
class CreateTemplateRequest {
  final String name;
  final String? slug;
  final Map<String, dynamic> document;
  final Map<String, dynamic>? variables;

  const CreateTemplateRequest({
    required this.name,
    required this.document,
    this.slug,
    this.variables,
  });

  Map<String, dynamic> toJson() => compact({
        'name': name,
        'slug': slug,
        'document': document,
        'variables': variables,
      });
}

/// Replaces a template's content (regenerates MJML+HTML, bumps version).
class UpdateTemplateRequest {
  final String name;
  final String? slug;
  final Map<String, dynamic> document;
  final Map<String, dynamic>? variables;

  const UpdateTemplateRequest({
    required this.name,
    required this.document,
    this.slug,
    this.variables,
  });

  Map<String, dynamic> toJson() => compact({
        'name': name,
        'slug': slug,
        'document': document,
        'variables': variables,
      });
}

/// Compiles a supplied document or a stored template (no persistence).
class PreviewTemplateRequest {
  /// In-flight builder document to compile. Takes precedence over [templateId].
  final Map<String, dynamic>? document;

  /// Compile a stored template's document instead.
  final String? templateId;

  /// Sample variables for the substitution preview.
  final Map<String, dynamic>? variables;

  const PreviewTemplateRequest({
    this.document,
    this.templateId,
    this.variables,
  });

  Map<String, dynamic> toJson() => compact({
        'document': document,
        'templateId': templateId,
        'variables': variables,
      });
}

/// Compiled output of a template preview.
class PreviewResult {
  final String mjml;
  final String html;
  final List<String> errors;

  const PreviewResult({
    required this.mjml,
    required this.html,
    required this.errors,
  });

  factory PreviewResult.fromJson(Map<String, dynamic> json) => PreviewResult(
        mjml: json['mjml'] as String,
        html: json['html'] as String,
        errors: (json['errors'] as List?)?.cast<String>() ?? const [],
      );
}
