import '../client.dart';
import '../json_utils.dart';
import '../models/template.dart';

/// Email-template management (`/v1/templates`). Requires an organization id.
class Templates {
  final MailStackClient _client;

  Templates(this._client);

  /// The organization's templates (summary view).
  Future<List<TemplateSummary>> list() async {
    final json = await _client.request('GET', '/v1/templates');
    return decodeList(json, TemplateSummary.fromJson);
  }

  /// One template (document + generated MJML/HTML).
  Future<Template> get(String id) async {
    final json = await _client.request(
        'GET', '/v1/templates/${Uri.encodeComponent(id)}');
    return Template.fromJson(json as Map<String, dynamic>);
  }

  /// Creates a Draft template.
  Future<Template> create(CreateTemplateRequest request) async {
    final json =
        await _client.request('POST', '/v1/templates', body: request.toJson());
    return Template.fromJson(json as Map<String, dynamic>);
  }

  /// Updates a template (regenerates MJML+HTML, bumps version).
  Future<Template> update(String id, UpdateTemplateRequest request) async {
    final json = await _client.request(
        'PUT', '/v1/templates/${Uri.encodeComponent(id)}',
        body: request.toJson());
    return Template.fromJson(json as Map<String, dynamic>);
  }

  /// Soft-deletes a template.
  Future<void> delete(String id) async {
    await _client.request('DELETE', '/v1/templates/${Uri.encodeComponent(id)}');
  }

  /// Publishes a template (Draft -> Published) so the send API can use it.
  Future<Template> publish(String id) async {
    final json = await _client.request(
        'POST', '/v1/templates/${Uri.encodeComponent(id)}/publish');
    return Template.fromJson(json as Map<String, dynamic>);
  }

  /// Compile-only preview of a supplied document or stored template (no
  /// persistence).
  Future<PreviewResult> preview(PreviewTemplateRequest request) async {
    final json = await _client.request('POST', '/v1/templates/preview',
        body: request.toJson());
    return PreviewResult.fromJson(json as Map<String, dynamic>);
  }
}
