import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_mark_viewed_request.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_task_response.dart';

part 'question_answer_main_task_data_source.g.dart';

@RestApi()
@injectable
abstract class QuestionAnswerMainTaskDataSource {
  @factoryMethod
  factory QuestionAnswerMainTaskDataSource(Dio dio) =>
      _QuestionAnswerMainTaskDataSource(dio);

  @GET('api/exercises/question-answer/tasks/')
  Future<List<QuestionAnswerMainTaskResponse>> getTasks({
    @Query('task_type_values') String? taskTypeValues,
    @Query('language_level_values') String? languageLevelValues,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST('api/exercises/question-answer/tasks/mark-viewed/')
  Future<void> markViewed(@Body() QuestionAnswerMainMarkViewedRequest request);
}
