import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/features/auth/data/data_sources/auth_data_source_impl.dart';
import 'package:room_flex/features/auth/data/repository/auth_data_repository.dart';
import 'package:room_flex/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:room_flex/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:room_flex/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:room_flex/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:room_flex/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';

import 'features/dashboard/presentation/provider/dashboard_provider.dart';
import 'features/splash_screen/presentation/provider/splash_screen_provider.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/properties/data/repository/properties_data_repository.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/configs/theme/theme_provider.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/features/dashboard/presentation/provider/announcement_provider.dart';
import 'package:room_flex/features/dashboard/data/repository/announcement_data_repository.dart';

import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import 'package:room_flex/configs/utils/shared_prefs.dart';
import 'package:room_flex/configs/resources/const/shared_pref_keys.dart';
import 'package:room_flex/features/auth/domain/usecases/get_profile_use_case.dart';

import 'package:room_flex/features/tenant_management/data/data_sources/tenant_data_sources.dart';
import 'package:room_flex/features/tenant_management/data/repository/tenant_management_data_repository.dart';
import 'package:room_flex/features/properties/data/data_sources/properties_data_source.dart';
import 'package:room_flex/features/dashboard/data/data_sources/dashboard_data_source.dart';
import 'package:room_flex/features/dashboard/data/repository/dashboard_data_repository.dart';
import 'package:room_flex/features/dashboard/data/data_sources/complaint_data_source.dart';
import 'package:room_flex/features/dashboard/data/repository/complaint_data_repository.dart';
import 'package:room_flex/features/dashboard/presentation/provider/complaint_provider.dart';
import 'package:room_flex/features/dashboard/data/data_sources/payment_data_source.dart';
import 'package:room_flex/features/dashboard/data/repository/payment_data_repository.dart';
import 'package:room_flex/features/dashboard/presentation/provider/payment_provider.dart';
import 'package:room_flex/features/dashboard/data/data_sources/announcement_data_source.dart';
import 'package:room_flex/features/dashboard/data/data_sources/notification_data_source.dart';
import 'package:room_flex/features/dashboard/data/repository/notification_data_repository.dart';
import 'package:room_flex/features/dashboard/presentation/provider/notification_provider.dart';
import 'package:room_flex/features/dashboard/data/data_sources/maintenance_data_source.dart';
import 'package:room_flex/features/dashboard/data/repository/maintenance_data_repository.dart';
import 'package:room_flex/features/dashboard/presentation/provider/maintenance_provider.dart';

class Injector extends StatelessWidget {
  final Widget myApp;

  Injector({super.key, required this.myApp});

  // SINGLETON NETWORKING SERVICE
  static final NetworkService _networkService = NetworkService(
    baseUrl: ApiConfig.baseUrl,
    getToken: () async =>
        SharedPrefs.getString(SharedPreferencesKey.accessToken),
    onUnauthenticated: () {
      SharedPrefs.clear();
    },
  );

  // AUTH REPOSITORIES
  final SignUpUseCase signUpUseCase = SignUpUseCase(
    repository: AuthDataRepository(
      authDataSources: AuthDataSourceImpl(networkService: _networkService),
    ),
  );
  final SignInUseCase signInUseCase = SignInUseCase(
    repository: AuthDataRepository(
      authDataSources: AuthDataSourceImpl(networkService: _networkService),
    ),
  );
  final ForgotPasswordUseCase forgotPasswordUseCase = ForgotPasswordUseCase(
    repository: AuthDataRepository(
      authDataSources: AuthDataSourceImpl(networkService: _networkService),
    ),
  );
  final ResetPasswordUseCase resetPasswordUseCase = ResetPasswordUseCase(
    repository: AuthDataRepository(
      authDataSources: AuthDataSourceImpl(networkService: _networkService),
    ),
  );
  final SignOutUseCase signOutUseCase = SignOutUseCase(
    repository: AuthDataRepository(
      authDataSources: AuthDataSourceImpl(networkService: _networkService),
    ),
  );

  late final AuthDataRepository _authRepository = AuthDataRepository(
    authDataSources: AuthDataSourceImpl(networkService: _networkService),
  );
  late final GetProfileUseCase getProfileUseCase = GetProfileUseCase(
    repository: _authRepository,
  );

  // TENANT REPOSITORY (WIRED TO NETWORK)
  late final TenantRepositoryImpl tenantRepository = TenantRepositoryImpl(
    dataSources: TenantDataSources(networkService: _networkService),
  );

  // PROPERTIES REPOSITORY (WIRED TO NETWORK)
  late final PropertiesDataRepository propertiesRepository =
      PropertiesDataRepository(
        dataSource: PropertiesDataSource(networkService: _networkService),
      );

  // DASHBOARD REPOSITORY
  late final DashboardDataRepository dashboardRepository =
      DashboardDataRepository(
        dataSource: DashboardDataSource(networkService: _networkService),
      );

  // PAYMENT REPOSITORY
  late final PaymentDataRepository paymentRepository = PaymentDataRepository(
    dataSource: PaymentDataSource(networkService: _networkService),
  );

  // COMPLAINT REPOSITORY
  late final ComplaintDataRepository complaintRepository =
      ComplaintDataRepository(
        dataSource: ComplaintDataSource(networkService: _networkService),
      );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(
          create: (_) =>
              AdminDashboardProvider(repository: dashboardRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => PaymentProvider(repository: paymentRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ComplaintProvider(repository: complaintRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            signInUseCase: signInUseCase,
            getProfileUseCase: getProfileUseCase,
            forgotPasswordUseCase: forgotPasswordUseCase,
            resetPasswordUseCase: resetPasswordUseCase,
            signOutUseCase: signOutUseCase,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PropertyProvider(repository: propertiesRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TenantProvider(repository: tenantRepository),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(
          create: (_) => AnnouncementProvider(
            repository: AnnouncementDataRepository(
              dataSource: AnnouncementDataSource(
                networkService: _networkService,
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(
            repository: NotificationDataRepository(
              dataSource: NotificationDataSource(
                networkService: _networkService,
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MaintenanceProvider(
            repository: MaintenanceDataRepository(
              dataSource: MaintenanceDataSource(
                networkService: _networkService,
              ),
            ),
          ),
        ),
      ],
      child: myApp,
    );
  }
}
