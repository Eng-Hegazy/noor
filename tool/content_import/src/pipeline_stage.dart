/// One stage of the content-import pipeline. Each concrete stage
/// (fetch, validate structure, validate licensing, ...) implements this
/// so the pipeline can run them in sequence and stop at the first
/// failure rather than importing partially-validated content.
abstract interface class PipelineStage<TIn, TOut> {
  String get name;
  Future<TOut> run(TIn input);
}

/// Raised by any stage that rejects input — e.g. missing provenance,
/// missing license doc URL, a duplicate content_id. Carries enough
/// context to fix the source data, not just "import failed".
class PipelineValidationError implements Exception {
  PipelineValidationError(this.stageName, this.message, {this.contentId});

  final String stageName;
  final String message;
  final String? contentId;

  @override
  String toString() =>
      'PipelineValidationError[$stageName]: $message'
      '${contentId != null ? ' (contentId: $contentId)' : ''}';
}
