import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/backups/presentation/pages/backups_page.dart';
import '../features/agenda/presentation/pages/agenda_page.dart';
import '../features/family/presentation/pages/family_page.dart';
import '../features/groups/presentation/pages/group_members_page.dart';
import '../features/groups/presentation/pages/meetings_page.dart';
import '../features/groups/presentation/pages/groups_page.dart';
import '../features/groups/presentation/pages/home_desk_page.dart';
import '../features/planner/presentation/pages/planner_page.dart';
import '../features/groups/presentation/pages/own_groups_page.dart';
import '../features/groups/presentation/pages/own_home_page.dart';
import '../features/hymnal/presentation/pages/hymn_page.dart';
import '../features/hymnal/presentation/pages/hymnal_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/manual/presentation/pages/manual_page.dart';
import '../features/nearby/presentation/pages/nearby_page.dart';
import '../features/assistant/presentation/pages/assistant_control_page.dart';
import '../features/assistant/presentation/pages/assistant_page.dart';
import '../features/assistant/presentation/pages/questions_page.dart';
import '../features/assistant/presentation/pages/trial_page.dart';
import '../features/assistant/presentation/pages/trials_page.dart';
import '../features/care/presentation/pages/care_desk_page.dart';
import '../features/care/presentation/pages/care_page.dart';
import '../features/emergency/presentation/pages/emergencies_page.dart';
import '../features/emergency/presentation/pages/emergency_board_page.dart';
import '../features/learning/presentation/pages/learning_desk_page.dart';
import '../features/learning/presentation/pages/learning_page.dart';
import '../features/market/presentation/pages/market_desk_page.dart';
import '../features/market/presentation/pages/market_page.dart';
import '../features/newcomers/presentation/pages/company_page.dart';
import '../features/newcomers/presentation/pages/newcomers_page.dart';
import '../features/notices/presentation/pages/notice_choices_page.dart';
import '../features/notices/presentation/pages/notices_page.dart';
import '../features/office/presentation/pages/office_clearances_page.dart';
import '../features/office/presentation/pages/office_declaration_page.dart';
import '../features/office/presentation/pages/office_declarations_page.dart';
import '../features/office/presentation/pages/office_event_page.dart';
import '../features/office/presentation/pages/office_events_page.dart';
import '../features/office/presentation/pages/office_groups_page.dart';
import '../features/office/presentation/pages/office_page.dart';
import '../features/office/presentation/pages/office_people_page.dart';
import '../features/office/presentation/pages/office_prayers_page.dart';
import '../features/office/presentation/pages/office_record_page.dart';
import '../features/office/presentation/pages/office_records_page.dart';
import '../features/office/presentation/pages/office_report_page.dart';
import '../features/office/presentation/pages/office_reports_page.dart';
import '../features/office/presentation/pages/office_visits_page.dart';
import '../features/prayer/presentation/pages/own_prayers_page.dart';
import '../features/prayer/presentation/pages/prayer_page.dart';
import '../features/privacy/presentation/pages/own_data_page.dart';
import '../features/privacy/presentation/pages/policy_page.dart';
import '../features/privacy/presentation/pages/privacy_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/safety/presentation/pages/community_person_page.dart';
import '../features/safety/presentation/pages/new_report_page.dart';
import '../features/safety/presentation/pages/safety_page.dart';
import '../features/talents/presentation/pages/contacts_page.dart';
import '../features/talents/presentation/pages/own_talents_page.dart';
import '../features/talents/presentation/pages/talents_page.dart';
import '../features/talents/presentation/widgets/members_only.dart';
import '../features/verification/presentation/pages/verification_page.dart';
import '../features/visits/presentation/pages/visits_page.dart';
import '../features/territory/presentation/pages/coverage_page.dart';
import '../features/territory/presentation/pages/distribution_page.dart';
import '../features/sharing/presentation/pages/sharing_desk_page.dart';
import '../features/sharing/presentation/pages/sharing_page.dart';
import '../features/sharing/presentation/pages/store_page.dart';
import '../features/sharing/presentation/pages/wanted_page.dart';
import '../features/trips/presentation/pages/passengers_page.dart';
import '../features/trips/presentation/pages/trips_page.dart';
import '../features/volunteers/presentation/pages/organize_service_page.dart';
import '../features/volunteers/presentation/pages/volunteer_list_page.dart';
import '../features/volunteers/presentation/pages/volunteers_page.dart';
import '../features/welcome/presentation/pages/welcome_page.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute route(String path, Widget page, [List<GoRoute> below = const []]) =>
      GoRoute(path: path, builder: (_, _) => page, routes: below);
  StatefulShellBranch branch(GoRoute route) =>
      StatefulShellBranch(routes: [route]);
  final router = GoRouter(
    initialLocation: '/inicio',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch(
            route('/inicio', const HomePage(), [
              route('avisos', const NoticesPage(), [
                route('preferencias', const NoticeChoicesPage()),
              ]),
              route('acompanamiento', const CompanyPage()),
              route('himnario', const HymnalPage(), [
                GoRoute(
                  path: ':page',
                  builder: (_, state) => HymnPage(
                    page: int.tryParse(state.pathParameters['page']!) ?? 1,
                  ),
                ),
              ]),
              route('oracion', const PrayerPage(), [
                route('mias', const OwnPrayersPage()),
              ]),
              route(
                'grupos',
                const MembersOnly(watched: true, child: GroupsPage()),
                [
                  route('mi-casa', const MembersOnly(child: OwnHomePage())),
                  route('mios', const MembersOnly(child: OwnGroupsPage()), [
                    GoRoute(
                      path: ':id',
                      builder: (_, state) => MembersOnly(
                        child: GroupMembersPage(
                          id: state.pathParameters['id']!,
                        ),
                      ),
                      routes: [
                        GoRoute(
                          path: 'reuniones',
                          builder: (_, state) => MembersOnly(
                            child: MeetingsPage(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]),
                ],
              ),
              route(
                'voluntariado',
                const MembersOnly(watched: true, child: VolunteersPage()),
                [
                  route(
                    'pedir',
                    const MembersOnly(
                      watched: true,
                      child: OrganizeServicePage(),
                    ),
                    [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => MembersOnly(
                          watched: true,
                          child: VolunteerListPage(
                            id: state.pathParameters['id']!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              route(
                'transporte',
                const MembersOnly(watched: true, child: TripsPage()),
                [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => MembersOnly(
                      child: PassengersPage(id: state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
              route(
                'emergencias',
                const MembersOnly(watched: true, child: EmergenciesPage()),
                [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => MembersOnly(
                      child: EmergencyBoardPage(
                        id: state.pathParameters['id']!,
                      ),
                    ),
                  ),
                ],
              ),
              route(
                'talleres',
                const MembersOnly(watched: true, child: LearningPage()),
              ),
              route(
                'emprendimientos',
                const MembersOnly(watched: true, child: MarketPage()),
              ),
              route('asistente', const AssistantPage()),
              route('se-necesita', const WantedPage()),
              route(
                'donaciones',
                const MembersOnly(watched: true, child: SharingPage()),
                [route('inventario', const MembersOnly(child: StorePage()))],
              ),
              route('cerca', const NearbyPage(), [
                GoRoute(
                  path: 'personas/:id',
                  builder: (_, state) => MembersOnly(
                    watched: true,
                    child: CommunityPersonPage(id: state.pathParameters['id']!),
                  ),
                ),
              ]),
            ]),
          ),
          branch(route('/primeros-pasos', const WelcomePage())),
          branch(route('/agenda', const AgendaPage())),
          branch(
            route(
              '/talentos',
              const MembersOnly(watched: true, child: TalentsPage()),
              [
                route('contactos', const MembersOnly(child: ContactsPage())),
                route('tuyos', const MembersOnly(child: OwnTalentsPage())),
                GoRoute(
                  path: 'personas/:id',
                  builder: (_, state) => MembersOnly(
                    watched: true,
                    child: CommunityPersonPage(id: state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ),
          branch(
            route('/perfil', const ProfilePage(), [
              route('datos', const OwnDataPage()),
              route('privacidad', const PrivacyPage()),
              route('seguridad', const SafetyPage(), [
                GoRoute(
                  path: 'denunciar',
                  builder: (_, state) => NewReportPage(
                    personId: state.uri.queryParameters['de'],
                    talentId: state.uri.queryParameters['talento'],
                  ),
                ),
              ]),
              route('talentos', const OwnTalentsPage()),
              route('familia', const FamilyPage()),
              route('visitas', const VisitsPage()),
              route('acompanamiento', const CarePage()),
              route('manual', const ManualPage()),
              route('administracion', const OfficePage(), [
                route('historial-de-respaldos', const BackupsPage()),
                route('denuncias', const OfficeReportsPage(), [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        OfficeReportPage(id: state.pathParameters['id']!),
                  ),
                ]),
                route('verificaciones', const OfficeDeclarationsPage(), [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => OfficeDeclarationPage(
                      accountId: state.pathParameters['id']!,
                    ),
                  ),
                ]),
                route('oracion', const OfficePrayersPage()),
                route('acompanamiento', const CareDeskPage()),
                route('talleres', const LearningDeskPage()),
                route('preguntas', const QuestionsPage()),
                route('asistente', const AssistantControlPage(), [
                  route('pruebas', const TrialsPage(), [
                    GoRoute(
                      path: ':id',
                      builder: (_, state) =>
                          TrialPage(state.pathParameters['id']!),
                    ),
                  ]),
                ]),
                route('emprendimientos', const MarketDeskPage()),
                route('donaciones', const SharingDeskPage()),
                route('inventario', const StorePage()),
                route('visitas', const OfficeVisitsPage()),
                route('personas', const OfficePeoplePage()),
                route('propuestas', const OfficeGroupsPage()),
                route('casas', const HomeDeskPage()),
                route('planificar', const PlannerPage()),
                route('autorizaciones', const OfficeClearancesPage()),
                route('nuevos', const NewcomersPage()),
                route('cobertura', const CoveragePage()),
                route('comunas', const DistributionPage()),
                route('agenda', const OfficeEventsPage(), [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        OfficeEventPage(id: state.pathParameters['id']!),
                  ),
                ]),
                route('fichas', const OfficeRecordsPage(), [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        OfficeRecordPage(id: state.pathParameters['id']!),
                  ),
                ]),
              ]),
              GoRoute(
                path: 'personas/:id',
                builder: (_, state) =>
                    CommunityPersonPage(id: state.pathParameters['id']!),
              ),
              route('verificacion', const VerificationPage()),
              route('politica', const PolicyPage()),
            ]),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
