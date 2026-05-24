import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'core/network/network_info.dart';

// Auth
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/domain/usecases/register.dart';

// Vocabulary
import 'features/vocabulary/data/datasources/dictionary_remote_datasource.dart';
import 'features/vocabulary/data/datasources/vocab_local_datasource.dart';
import 'features/vocabulary/data/datasources/vocab_remote_datasource.dart';
import 'features/vocabulary/data/repositories/dictionary_repository_impl.dart';
import 'features/vocabulary/data/repositories/vocab_repository_impl.dart';
import 'features/vocabulary/domain/repositories/dictionary_repository.dart';
import 'features/vocabulary/domain/repositories/vocab_repository.dart';
import 'features/vocabulary/domain/usecases/get_vocabulary_list.dart';
import 'features/vocabulary/domain/usecases/lookup_word.dart';
import 'features/vocabulary/domain/usecases/save_selected_meanings.dart';
import 'features/vocabulary/domain/usecases/sync_vocabulary.dart';

// Quiz
import 'features/quiz/data/repositories/quiz_repository_impl.dart';
import 'features/quiz/domain/repositories/quiz_repository.dart';
import 'features/quiz/domain/usecases/generate_quiz.dart';

// Fill Letters
import 'features/fill_letters/data/repositories/fill_letters_repository_impl.dart';
import 'features/fill_letters/domain/repositories/fill_letters_repository.dart';
import 'features/fill_letters/domain/usecases/generate_fill_question.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Register all dependencies.
///
/// Called once in main() before runApp().
void initDependencies() {
  // ─── External ───
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => Dio());

  // ─── Core ───
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  // ─── Auth ───
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // ─── Vocabulary ───
  sl.registerLazySingleton(() => DictionaryRemoteDataSource(sl()));
  sl.registerLazySingleton(() => VocabRemoteDataSource(sl(), sl()));
  sl.registerLazySingleton(() => VocabLocalDataSource());
  sl.registerLazySingleton<DictionaryRepository>(
    () => DictionaryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<VocabRepository>(
    () => VocabRepositoryImpl(sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => LookupWordUseCase(sl()));
  sl.registerLazySingleton(() => SaveSelectedMeaningsUseCase(sl()));
  sl.registerLazySingleton(() => GetVocabularyListUseCase(sl()));
  sl.registerLazySingleton(() => SyncVocabularyUseCase(sl()));

  // ─── Quiz ───
  sl.registerLazySingleton<QuizRepository>(
    () => QuizRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GenerateQuizUseCase(sl()));

  // ─── Fill Letters ───
  sl.registerLazySingleton<FillLettersRepository>(
    () => FillLettersRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GenerateFillQuestionUseCase(sl()));
}
