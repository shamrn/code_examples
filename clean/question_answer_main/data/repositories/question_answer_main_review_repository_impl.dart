import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:speak_ai/common/services/loggers/external_logger/external_api_error_logger.dart';
import 'package:speak_ai/common/services/loggers/external_logger/external_log_details.dart';
import 'package:speak_ai/features/common/helpers/api_error_helper.dart';
import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/data_sources/question_answer_main_review_data_source.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/mappers/question_answer_main_review_response_mapper.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/repositories/question_answer_main_review_repository.dart';

@Injectable(as: QuestionAnswerMainReviewRepository)
class QuestionAnswerMainReviewRepositoryImpl
    implements QuestionAnswerMainReviewRepository {
  const QuestionAnswerMainReviewRepositoryImpl({
    required QuestionAnswerMainReviewDataSource reviewDataSource,
    required ExternalApiErrorLogger externalApiErrorLogger,
  }) : _reviewDataSource = reviewDataSource,
       _externalApiErrorLogger = externalApiErrorLogger;

  final QuestionAnswerMainReviewDataSource _reviewDataSource;
  final ExternalApiErrorLogger _externalApiErrorLogger;

  @override
  Future<Result<QuestionAnswerMainErrors, QuestionAnswerMainReviewEntity>>
  review({required int taskId, required String audioPath}) async {
    try {
      final response = await _reviewDataSource.review(
        taskId: taskId,
        audioFile: File(audioPath),
      );

      return Success(response.toEntity());
    } on DioException catch (exception, stackTrace) {
      await _externalApiErrorLogger.logDioException(
        exception,
        stackTrace,
        methodName: 'QuestionAnswerMainReviewRepositoryImpl.review',
        details: _buildLogDetails(taskId: taskId, audioPath: audioPath),
      );

      return Error(_handleDioException(exception));
    } on Exception catch (exception, stackTrace) {
      await _externalApiErrorLogger.logException(
        exception,
        stackTrace,
        methodName: 'QuestionAnswerMainReviewRepositoryImpl.review',
        details: _buildLogDetails(taskId: taskId, audioPath: audioPath),
      );

      return const Error(QuestionAnswerMainErrors.unknown());
    }
  }

  List<Map<String, dynamic>> _buildLogDetails({
    required int taskId,
    required String audioPath,
  }) => [
    ExternalLogDetails.feature('question_answer'),
    ExternalLogDetails.operation('review'),
    ExternalLogDetails.entityId('task', taskId),
    ExternalLogDetails.flag('has_audio_path', audioPath.isNotEmpty),
  ];

  QuestionAnswerMainErrors _handleDioException(DioException dioException) {
    final serverMessage = ApiErrorHelper.getErrorMessage(dioException);

    if (dioException.response?.statusCode == HttpStatus.paymentRequired) {
      return QuestionAnswerMainErrors.balanceEmpty(message: serverMessage);
    }

    return QuestionAnswerMainErrors.server(message: serverMessage);
  }
}
