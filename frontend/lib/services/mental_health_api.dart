import '../models/diagnosis.dart';
import '../models/education_article.dart';
import '../models/history_item.dart';
import '../models/intervention.dart';
import '../models/question.dart';
import 'api_client.dart';

class MentalHealthApi {
  final ApiClient _client;

  MentalHealthApi(this._client);

  Future<List<Question>> fetchQuestions() async {
    final json = await _client.get('/api/questions');
    final list = (json as List).cast<dynamic>();
    return list
        .map((e) => Question.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<DiagnosisResult> submitDiagnosis(List<int> answers) async {
    final json = await _client.post('/api/diagnosis', {'answers': answers});
    return DiagnosisResult.fromJson((json as Map).cast<String, dynamic>());
  }

  Future<List<HistoryItem>> fetchHistory() async {
    final json = await _client.get('/api/history');
    final list = (json as List).cast<dynamic>();
    return list
        .map((e) => HistoryItem.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<EducationArticle>> fetchEducation() async {
    final json = await _client.get('/api/education');
    final list = (json as List).cast<dynamic>();
    return list
        .map((e) => EducationArticle.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<Intervention> fetchIntervention(String symptom) async {
    final json = await _client.get('/api/intervention/$symptom');
    return Intervention.fromJson((json as Map).cast<String, dynamic>());
  }
}

