import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:speak_ai/common/services/loggers/external_logger/external_api_error_logger.dart';
import 'package:speak_ai/common/services/loggers/external_logger/external_log_details.dart';
import 'package:speak_ai/features/common/helpers/api_query_csv_helper.dart';
import 'package:speak_ai/features/common/helpers/latest_cancelable_request_helper.dart';
import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/data_sources/question_answer_main_task_data_source.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/mappers/question_answer_main_task_response_mapper.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_mark_viewed_request.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_filter_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/repositories/question_answer_main_task_repository.dart';

@Injectable(as: QuestionAnswerMainTaskRepository)
class QuestionAnswerMainTaskRepositoryImpl
    implements QuestionAnswerMainTaskRepository {
  QuestionAnswerMainTaskRepositoryImpl({
    required QuestionAnswerMainTaskDataSource taskDataSource,
    required ExternalApiErrorLogger externalApiErrorLogger,
  }) : _taskDataSource = taskDataSource,
       _externalApiErrorLogger = externalApiErrorLogger;

  final QuestionAnswerMainTaskDataSource _taskDataSource;
  final ExternalApiErrorLogger _externalApiErrorLogger;

  final LatestCancelableRequestHelper<
    Result<QuestionAnswerMainErrors, List<QuestionAnswerMainTaskEntity>>
  >
  _getTasksLatest =
      LatestCancelableRequestHelper<
        Result<QuestionAnswerMainErrors, List<QuestionAnswerMainTaskEntity>>
      >();

  void dispose() {
    _getTasksLatest.dispose();
  }

  @override
  Future<Result<QuestionAnswerMainErrors, List<QuestionAnswerMainTaskEntity>>>
  getTasks(QuestionAnswerMainFilterEntity filter) {
    return _getTasksLatest.run((cancelToken) async {
      final taskTypeValues = _mapTaskTypes(filter.taskTypes);

      try {
        final response = await _taskDataSource.getTasks(
          taskTypeValues: ApiQueryCsvHelper.format(taskTypeValues),
          languageLevelValues: ApiQueryCsvHelper.format(
            filter.languageLevelValues,
          ),
          cancelToken: cancelToken,
        );

        return Success(
          response.map((taskResponse) => taskResponse.toEntity()).toList(),
        );
      } on DioException catch (exception, stackTrace) {
        if (exception.type == DioExceptionType.cancel) {
          rethrow;
        }

        await _externalApiErrorLogger.logDioException(
          exception,
          stackTrace,
          methodName: 'QuestionAnswerMainTaskRepositoryImpl.getTasks',
          details: _buildGetTasksLogDetails(
            taskTypeValues: taskTypeValues,
            languageLevelValues: filter.languageLevelValues,
          ),
        );

        return const Error(QuestionAnswerMainErrors.server());
      } on Exception catch (exception, stackTrace) {
        await _externalApiErrorLogger.logException(
          exception,
          stackTrace,
          methodName: 'QuestionAnswerMainTaskRepositoryImpl.getTasks',
          details: _buildGetTasksLogDetails(
            taskTypeValues: taskTypeValues,
            languageLevelValues: filter.languageLevelValues,
          ),
        );

        return const Error(QuestionAnswerMainErrors.unknown());
      }
    });
  }

  @override
  Future<void> markViewed(List<int> taskIds) async {
    try {
      await _taskDataSource.markViewed(
        QuestionAnswerMainMarkViewedRequest(taskIds: taskIds),
      );
    } on DioException catch (exception, stackTrace) {
      await _externalApiErrorLogger.logDioException(
        exception,
        stackTrace,
        methodName: 'QuestionAnswerMainTaskRepositoryImpl.markViewed',
        details: _buildMarkViewedLogDetails(taskIds),
      );
    } on Exception catch (exception, stackTrace) {
      await _externalApiErrorLogger.logException(
        exception,
        stackTrace,
        methodName: 'QuestionAnswerMainTaskRepositoryImpl.markViewed',
        details: _buildMarkViewedLogDetails(taskIds),
      );
    }
  }

  List<String> _mapTaskTypes(List<QuestionAnswerTaskType> taskTypes) {
    return taskTypes.map((taskType) => taskType.toJson()).toList();
  }

  List<Map<String, dynamic>> _buildGetTasksLogDetails({
    required List<String> taskTypeValues,
    required List<String> languageLevelValues,
  }) {
    return [
      ExternalLogDetails.feature('question_answer'),
      ExternalLogDetails.operation('get_tasks'),
      ExternalLogDetails.values({
        'task_type_values': taskTypeValues,
        'language_level_values': languageLevelValues,
      }),
    ];
  }

  List<Map<String, dynamic>> _buildMarkViewedLogDetails(List<int> taskIds) {
    return [
      ExternalLogDetails.feature('question_answer'),
      ExternalLogDetails.operation('mark_viewed'),
      ExternalLogDetails.values({'task_ids_count': taskIds.length}),
    ];
  }
}
