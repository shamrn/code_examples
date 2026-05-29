import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_review_response.dart';

part 'question_answer_main_review_data_source.g.dart';

@RestApi()
@injectable
abstract class QuestionAnswerMainReviewDataSource {
  @factoryMethod
  factory QuestionAnswerMainReviewDataSource(Dio dio) =>
      _QuestionAnswerMainReviewDataSource(dio);

  @POST('api/exercises/question-answer/review/')
  @MultiPart()
  Future<QuestionAnswerMainReviewResponse> review({
    @Part(name: 'task_id') required int taskId,
    @Part(name: 'audio_file') required File audioFile,
  });
}
