import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'brand.dart';
import 'settings.dart';

class DemoSession extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String displayName) => state = displayName;
  void close() => state = null;
}

final demoSessionProvider = NotifierProvider<DemoSession, String?>(
  DemoSession.new,
);

List<GoRoute> accessRoutes(TaxiRole role) => [
  GoRoute(
    path: '/welcome',
    builder: (_, _) => WelcomeScreen(role: role),
  ),
  GoRoute(
    path: '/login',
    builder: (_, _) => AccessScreen(role: role),
  ),
  GoRoute(
    path: '/signup',
    builder: (_, _) => AccessScreen(role: role, registration: true),
  ),
];

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.role});
  final TaxiRole role;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final driver = widget.role == TaxiRole.driver;
    final titles = driver
        ? [
            context.tr('Your road. Your rhythm.', 'طريقك وإيقاعك'),
            context.tr('Choose when to drive', 'قد في الوقت الذي يناسبك'),
            context.tr('See every trip clearly', 'تابع كل رحلة بوضوح'),
          ]
        : [
            context.tr('The city is yours.', 'المدينة بين يديك'),
            context.tr('Plan before you go', 'خطّط قبل الانطلاق'),
            context.tr('Ride on your terms', 'تنقّل على طريقتك'),
          ];
    final descriptions = driver
        ? [
            context.tr(
              'Get to know your workspace for requests, trips and earnings.',
              'تعرّف على مساحة إدارة الطلبات والرحلات والأرباح.',
            ),
            context.tr(
              'Try going online to see a sample request and its pickup details.',
              'جرّب تفعيل التوفر لعرض طلب تجريبي وتفاصيل الالتقاء.',
            ),
            context.tr(
              'Explore the steps from accepting a request to completing a trip.',
              'استعرض خطوات الرحلة من قبول الطلب حتى إكمالها.',
            ),
          ]
        : [
            context.tr(
              'Meet a simpler way to plan your next ride across the city.',
              'تعرّف على طريقة أبسط لتخطيط رحلتك القادمة عبر المدينة.',
            ),
            context.tr(
              'Choose a pickup, preview a route and compare ride options.',
              'اختر نقطة الالتقاء واستعرض المسار وقارن خيارات المركبات.',
            ),
            context.tr(
              'Explore the demo with illustrative locations and sample fares.',
              'استكشف المحاكاة باستخدام مواقع توضيحية وأسعار تجريبية.',
            ),
          ];
    return _AccessLayout(
      role: widget.role,
      imageTitle: context.tr(
        'Made for the way you move.',
        'صُمم لطريقتك في التنقّل.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SimulationBadge(),
          ),
          const SizedBox(height: 21),
          _PageHeading(title: titles[_page], subtitle: descriptions[_page]),
          const SizedBox(height: 30),
          Row(
            children: List.generate(titles.length, (index) {
              final active = _page == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: active ? 28 : 8,
                height: 8,
                margin: const EdgeInsetsDirectional.only(end: 7),
                decoration: BoxDecoration(
                  color: active
                      ? taxiGold
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () {
              if (_page == titles.length - 1) {
                context.go('/signup');
              } else {
                setState(() => _page++);
              }
            },
            child: Text(
              _page == titles.length - 1
                  ? context.tr('Create an account', 'إنشاء حساب')
                  : context.tr('Continue', 'متابعة'),
            ),
          ),
          const SizedBox(height: 10),
          if (_page > 0)
            TextButton(
              onPressed: () => setState(() => _page--),
              child: Text(context.tr('Previous', 'السابق')),
            ),
          TextButton(
            onPressed: () => context.go('/'),
            child: Text(context.tr('Explore demo', 'استكشاف المحاكاة')),
          ),
        ],
      ),
    );
  }
}

class AccessScreen extends ConsumerStatefulWidget {
  const AccessScreen({
    super.key,
    required this.role,
    this.registration = false,
  });
  final TaxiRole role;
  final bool registration;

  @override
  ConsumerState<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends ConsumerState<AccessScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registration = widget.registration;
    final heading = registration
        ? context.tr('Create your account', 'أنشئ حسابك')
        : context.tr('Welcome back', 'أهلًا بعودتك');
    return _AccessLayout(
      role: widget.role,
      imageTitle: context.tr('Go further, together.', 'نذهب أبعد معًا.'),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SimulationBadge(),
              ),
              const SizedBox(height: 18),
              _PageHeading(
                title: heading,
                subtitle: context.tr(
                  'Use sample details to open a local demo session.',
                  'استخدم بيانات تجريبية لفتح جلسة محلية.',
                ),
              ),
              const SizedBox(height: 24),
              if (registration) ...[
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: context.tr('Display name', 'اسم العرض'),
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? context.tr('Enter a display name.', 'أدخل اسم العرض.')
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                textDirection: TextDirection.ltr,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: context.tr('Email address', 'البريد الإلكتروني'),
                ),
                validator: (value) {
                  if (!RegExp(
                    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                  ).hasMatch((value ?? '').trim())) {
                    return context.tr(
                      'Enter a valid example email.',
                      'أدخل بريدًا إلكترونيًا تجريبيًا صالحًا.',
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: _obscure,
                enableSuggestions: false,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: context.tr('Sample password', 'كلمة مرور تجريبية'),
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? context.tr(
                            'Show sample password',
                            'إظهار كلمة المرور التجريبية',
                          )
                        : context.tr(
                            'Hide sample password',
                            'إخفاء كلمة المرور التجريبية',
                          ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) => (value?.length ?? 0) < 8
                    ? context.tr(
                        'Use at least eight characters.',
                        'استخدم ثمانية أحرف على الأقل.',
                      )
                    : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  ref
                      .read(demoSessionProvider.notifier)
                      .open(registration ? _name.text.trim() : 'Demo');
                  context.go('/');
                },
                child: Text(
                  registration
                      ? context.tr('Create demo account', 'إنشاء حساب تجريبي')
                      : context.tr('Sign in to demo', 'دخول إلى المحاكاة'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () =>
                    context.go(registration ? '/login' : '/signup'),
                child: Text(
                  registration
                      ? context.tr(
                          'Already have an account? Sign in',
                          'لديك حساب؟ سجّل الدخول',
                        )
                      : context.tr(
                          'New to TaxiGo? Create an account',
                          'جديد في TaxiGo؟ أنشئ حسابًا',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 41,
            fontWeight: FontWeight.w900,
            height: 1.05,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 11),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _AccessLayout extends StatelessWidget {
  const _AccessLayout({
    required this.role,
    required this.child,
    required this.imageTitle,
  });
  final TaxiRole role;
  final Widget child;
  final String imageTitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/city.webp',
                              package: 'taxigo_ui',
                              fit: BoxFit.cover,
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.center,
                                  colors: [
                                    Color(0xE0142322),
                                    Color(0x00142322),
                                  ],
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              bottom: 36,
                              start: 34,
                              end: 34,
                              child: Text(
                                imageTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 46,
                                  height: 1.04,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            TextButton(
                              onPressed: () => context.go('/'),
                              child: TaxiLogo(driver: role == TaxiRole.driver),
                            ),
                            const Spacer(),
                            const LanguageButton(),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(21, 12, 21, 26),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 430),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!wide) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(19),
                                      child: Image.asset(
                                        'assets/city.webp',
                                        package: 'taxigo_ui',
                                        fit: BoxFit.cover,
                                        height: 142,
                                      ),
                                    ),
                                    const SizedBox(height: 17),
                                  ],
                                  if (wide) const SizedBox(height: 55),
                                  TaxiPanel(child: child),
                                  const SizedBox(height: 14),
                                  Text(
                                    context.tr(
                                      'TaxiGo · Development experience',
                                      'TaxiGo · تجربة تطوير',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
