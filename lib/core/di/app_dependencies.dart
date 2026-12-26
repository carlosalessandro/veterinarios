import '../../data/datasources/agendamento_datasource.dart';
import '../../data/datasources/agendamento_datasource_impl.dart';
import '../../data/datasources/cliente_datasource.dart';
import '../../data/datasources/cliente_datasource_impl.dart';
import '../../data/datasources/comprovante_datasource.dart';
import '../../data/datasources/comprovante_datasource_impl.dart';
import '../../data/datasources/funcionario_datasource.dart';
import '../../data/datasources/funcionario_datasource_impl.dart';
import '../../data/datasources/raca_datasource_impl.dart';
import '../../data/repositories/agendamento_repository_impl.dart';
import '../../data/services/ollama_vision_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/cliente_repository_impl.dart';
import '../../data/repositories/comprovante_repository_impl.dart';
import '../../data/repositories/funcionario_repository_impl.dart';
import '../../data/repositories/raca_repository_impl.dart';
import '../../domain/repositories/agendamento_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/cliente_repository.dart';
import '../../domain/repositories/comprovante_repository.dart';
import '../../domain/repositories/funcionario_repository.dart';
import '../../domain/repositories/raca_repository.dart';
import '../config/app_environment.dart';
import '../database/app_database.dart';
import 'app_database_factory.dart';

/// Composition root: monta o grafo de dependencias uma unica vez.
/// E aqui — e so aqui — que se escolhe SQLite (dev) ou PostgreSQL (prod).
/// Telas e ViewModels recebem apenas as interfaces dos repositorios.
class AppDependencies {
  AppDependencies({
    required this.environment,
    required this.ollamaVisionService,
    required this.database,
    required this.clienteRepository,
    required this.funcionarioRepository,
    required this.agendamentoRepository,
    required this.comprovanteRepository,
    required this.racaRepository,
    required this.authRepository,
  });

  final AppEnvironment environment;

  /// IA local (Ollama) usada pela tela de identificacao.
  final OllamaVisionService ollamaVisionService;

  final AppDatabase database;
  final ClienteRepository clienteRepository;
  final FuncionarioRepository funcionarioRepository;
  final AgendamentoRepository agendamentoRepository;
  final ComprovanteRepository comprovanteRepository;

  /// Catalogo estatico de especies/racas (sem banco).
  final RacaRepository racaRepository;
  final AuthRepository authRepository;

  factory AppDependencies.create(AppEnvironment environment) {
    // SQLite/PostgreSQL no IO; banco em memoria na web (ver factory).
    final AppDatabase database = createAppDatabase(environment);

    final ClienteDatasource clienteDatasource = ClienteDatasourceImpl(database);
    final FuncionarioDatasource funcionarioDatasource =
        FuncionarioDatasourceImpl(database);
    final AgendamentoDatasource agendamentoDatasource =
        AgendamentoDatasourceImpl(database);
    final ComprovanteDatasource comprovanteDatasource =
        ComprovanteDatasourceImpl(database);

    return AppDependencies(
      environment: environment,
      ollamaVisionService: OllamaVisionService(
        baseUrl: environment.ollamaBaseUrl,
        model: environment.ollamaModel,
      ),
      database: database,
      clienteRepository: ClienteRepositoryImpl(clienteDatasource),
      funcionarioRepository: FuncionarioRepositoryImpl(funcionarioDatasource),
      agendamentoRepository: AgendamentoRepositoryImpl(agendamentoDatasource),
      comprovanteRepository: ComprovanteRepositoryImpl(comprovanteDatasource),
      racaRepository: RacaRepositoryImpl(RacaDatasourceImpl()),
      authRepository: AuthRepositoryImpl(funcionarioDatasource),
    );
  }
}
