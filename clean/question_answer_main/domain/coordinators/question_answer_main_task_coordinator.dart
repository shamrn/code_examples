import 'package:collection/collection.dart';
import 'package:injectable/injectable.dart';
import 'package:speak_ai/features/common/helpers/debounce_helper.dart';
import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_filter_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/repositories/question_answer_main_task_repository.dart';

@injectable
class QuestionAnswerMainTaskCoordinator {
  QuestionAnswerMainTaskCoordinator({
    required QuestionAnswerMainTaskRepository taskRepository,
  }) : _taskRepository = taskRepository;

  final QuestionAnswerMainTaskRepository _taskRepository;

  final List<QuestionAnswerMainTaskEntity> _entityList = [];
  final List<int> _taskIds = [];

  final _markViewedDebouncer = DebounceHelper(const Duration(seconds: 1));

  int _currentTaskIndex = 0;
  QuestionAnswerMainFilterEntity? _previousFilter;

  bool get _isTaskListEmpty => _entityList.isEmpty;

  bool get _isTaskListEnded => _currentTaskIndex >= _entityList.length;

  bool _isFilterUpdated(QuestionAnswerMainFilterEntity filter) =>
      filter != _previousFilter;

  Future<Result<QuestionAnswerMainErrors, QuestionAnswerMainTaskEntity?>>
  getTask(QuestionAnswerMainFilterEntity filter) async {
    final isFilterUpdated = _isFilterUpdated(filter);

    if (isFilterUpdated) {
      _resetTasks(filter);
    }

    if (!isFilterUpdated) _markViewed();

    if (_shouldLoadTasks(isFilterUpdated)) {
      final errorsOrTasks = await _loadTasks(filter);

      if (errorsOrTasks.isError) {
        return Error(errorsOrTasks.error);
      }
    }

    final entity = _entityList.elementAtOrNull(_currentTaskIndex);

    if (entity != null) _currentTaskIndex++;

    return Success(entity);
  }

  bool _shouldLoadTasks(bool isFilterUpdated) =>
      _isTaskListEmpty || isFilterUpdated || _isTaskListEnded;

  void _resetTasks(QuestionAnswerMainFilterEntity filter) {
    _previousFilter = filter;
    _entityList.clear();
    _currentTaskIndex = 0;
  }

  Future<Result<QuestionAnswerMainErrors, void>> _loadTasks(
    QuestionAnswerMainFilterEntity filter,
  ) async {
    await _submitViewedTasks();

    final errorsOrEntityList = await _taskRepository.getTasks(filter);

    if (errorsOrEntityList.isError) {
      return Error(errorsOrEntityList.error);
    }

    _entityList.addAll(errorsOrEntityList.success);

    return const Success(null);
  }

  void _markViewed() {
    if (_currentTaskIndex == 0) return;

    final entity = _entityList.elementAtOrNull(_currentTaskIndex - 1);

    if (entity == null) return;

    _taskIds.add(entity.id);

    _markViewedDebouncer.run(_submitViewedTasks);
  }

  Future<void> _submitViewedTasks() async {
    if (_taskIds.isEmpty) return;

    final ids = List<int>.from(_taskIds);
    _taskIds.clear();

    await _taskRepository.markViewed(ids);
  }

  void dispose() {
    _markViewedDebouncer.dispose();
  }
}
