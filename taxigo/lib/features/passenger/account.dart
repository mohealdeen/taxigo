import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'journey.dart';
import 'planner.dart';
import 'style.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final user = ref.watch(demoSessionProvider);
    return RiderFrame(
      ReadingPane([
        title(c.tr('Account', 'الحساب')),
        const SizedBox(height: 14),
        Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: gold,
              child: Icon(
                user == null ? Icons.person_outline : Icons.person,
                color: ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(user ?? c.tr('Guest rider', 'راكب زائر'), size: 19),
                  sub(c, c.tr('Local demo profile', 'ملف تجريبي محلي')),
                ],
              ),
            ),
            const DemoTag(),
          ],
        ),
        const SizedBox(height: 14),
        if (user == null)
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => c.go('/login'),
                  child: Text(c.tr('Sign in', 'تسجيل الدخول')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => c.go('/signup'),
                  child: Text(c.tr('Create account', 'إنشاء حساب')),
                ),
              ),
            ],
          ),
        Section(c.tr('Preferences', 'التفضيلات')),
        for (final (key, icon, label) in [
          ('profile', Icons.person_outline, c.tr('Profile', 'الملف الشخصي')),
          (
            'addresses',
            Icons.bookmark_outline,
            c.tr('Saved addresses', 'العناوين المحفوظة'),
          ),
          (
            'payment',
            Icons.wallet_outlined,
            c.tr('Payment methods', 'طرق الدفع'),
          ),
          ('language', Icons.translate, c.tr('Language', 'اللغة')),
          (
            'notifications',
            Icons.notifications_outlined,
            c.tr('Notifications', 'الإشعارات'),
          ),
          (
            'help',
            Icons.support_agent,
            c.tr('Help and support', 'المساعدة والدعم'),
          ),
        ])
          ActionRow(icon, label, () => c.go('/settings/$key')),
        ActionRow(
          Icons.explore_outlined,
          c.tr('Welcome guide', 'دليل البداية'),
          () => c.go('/welcome'),
        ),
        if (user != null)
          TextButton(
            onPressed: ref.read(demoSessionProvider.notifier).close,
            child: Text(c.tr('Sign out', 'تسجيل الخروج')),
          ),
      ]),
      index: 2,
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage(this.page, {super.key});
  final String page;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final j = RiderScope.of(c), user = ref.watch(demoSessionProvider);
    final heading = switch (page) {
      'profile' => c.tr('Profile', 'الملف الشخصي'),
      'addresses' => c.tr('Saved addresses', 'العناوين المحفوظة'),
      'payment' => c.tr('Payment methods', 'طرق الدفع'),
      'language' => c.tr('Language', 'اللغة'),
      'notifications' => c.tr('Notifications', 'الإشعارات'),
      _ => c.tr('Help and support', 'المساعدة والدعم'),
    };
    return RiderFrame(
      ReadingPane([
        if (page == 'addresses') ...[
          ActionRow(
            Icons.home_outlined,
            c.tr('Home', 'المنزل'),
            () => c.go('/search/home'),
            detail: j.home.name(c),
          ),
          ActionRow(
            Icons.work_outline,
            c.tr('Work', 'العمل'),
            () => c.go('/search/work'),
            detail: j.work.name(c),
          ),
        ],
        if (page == 'payment') ...[
          ActionRow(
            Icons.wallet_outlined,
            methodName(c, j.payment),
            () => paymentSheet(c),
            detail: c.tr('Default payment method', 'طريقة الدفع الافتراضية'),
          ),
          sub(
            c,
            c.tr(
              'Simulated payments. No payment details are collected.',
              'الدفع تجريبي. لا نجمع أي بيانات دفع.',
            ),
          ),
        ],
        if (page == 'language')
          for (final (code, label) in [('en', 'English'), ('ar', 'العربية')])
            ActionRow(
              Icons.translate,
              label,
              () {
                if (ref.read(taxiLocaleProvider).languageCode != code) {
                  ref.read(taxiLocaleProvider.notifier).toggle();
                }
              },
              trailing: Icon(
                ref.watch(taxiLocaleProvider).languageCode == code
                    ? Icons.check_circle
                    : Icons.circle_outlined,
              ),
            ),
        if (page == 'profile') ...[
          ActionRow(
            Icons.person_outline,
            user ?? c.tr('Guest rider', 'راكب زائر'),
            null,
            detail: c.tr('Local demo profile', 'ملف تجريبي محلي'),
          ),
          if (user == null)
            FilledButton(
              onPressed: () => c.go('/login'),
              child: Text(c.tr('Sign in', 'تسجيل الدخول')),
            )
          else
            TextFormField(
              initialValue: user,
              decoration: InputDecoration(
                labelText: c.tr('Display name', 'الاسم الظاهر'),
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (v) {
                if (v.trim().isNotEmpty) {
                  ref.read(demoSessionProvider.notifier).open(v.trim());
                  notice(c, c.tr('Profile updated', 'تم تحديث الملف'));
                }
              },
            ),
        ],
        if (page == 'notifications')
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: j.alerts,
            onChanged: (v) {
              j.alerts = v;
              j.save();
            },
            title: Text(
              c.tr('In-app ride updates', 'تحديثات الرحلة داخل التطبيق'),
            ),
            subtitle: Text(
              c.tr(
                'Show a notice when your demo driver is assigned.',
                'عرض تنبيه عند تعيين السائق التجريبي.',
              ),
            ),
          ),
        if (page == 'help')
          for (final (q, a) in [
            (
              c.tr('How do I book a ride?', 'كيف أحجز رحلة؟'),
              c.tr(
                'Choose Where to?, select a destination, compare vehicles and confirm your simulated booking.',
                'اضغط «إلى أين؟»، ثم اختر وجهة وقارن المركبات وأكّد الحجز التجريبي.',
              ),
            ),
            (
              c.tr('How do I change pickup?', 'كيف أعدّل نقطة الانطلاق؟'),
              c.tr(
                'Tap the pickup address on the home screen. Search, use GPS or place a pin.',
                'اضغط على عنوان الانطلاق في الشاشة الرئيسية وابحث أو استخدم موقع جهازك أو حرّك الدبوس.',
              ),
            ),
            (
              c.tr('Can I contact support?', 'هل يمكنني التواصل مع الدعم؟'),
              c.tr(
                'This local demo has no staffed support channel.',
                'لا توجد قناة دعم بشرية في هذه المحاكاة المحلية.',
              ),
            ),
          ])
            ExpansionTile(
              title: Text(q),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [Text(a)],
            ),
      ]),
      heading: heading,
      nav: false,
      back: () => c.go('/account'),
    );
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomePage> {
  int page = 0;
  @override
  Widget build(BuildContext c) {
    final slides = [
      (
        Car.economy,
        c.tr('Pick your meeting point', 'اختر مكان اللقاء'),
        c.tr(
          'Search an address or move the pickup pin on the map.',
          'ابحث عن عنوان أو حرّك دبوس الانطلاق على الخريطة.',
        ),
      ),
      (
        Car.business,
        c.tr('Find your kind of ride', 'اختر المركبة التي تناسبك'),
        c.tr(
          'Compare the cars, space and estimated fares before you book.',
          'قارن المركبات والسعة والأسعار التقديرية قبل الحجز.',
        ),
      ),
      (
        Car.electric,
        c.tr('Follow your driver', 'تابع سائقك'),
        c.tr(
          'Watch your simulated driver approach and review your trip afterwards.',
          'تابع اقتراب السائق التجريبي وراجع تفاصيل الرحلة بعد انتهائها.',
        ),
      ),
    ];
    final s = slides[page];
    return RiderFrame(
      ReadingPane([
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: DemoTag(),
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: soft(c),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(18),
          child: Image.asset(s.$1.asset),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsetsDirectional.only(end: 4),
                width: i == page ? 24 : 7,
                height: 5,
                color: i == page ? gold : line(c),
              ),
          ],
        ),
        const SizedBox(height: 12),
        title(s.$2),
        sub(c, s.$3),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (page < 2) {
              setState(() => page++);
            } else {
              c.go('/');
            }
          },
          child: Text(
            page == 2
                ? c.tr('Explore the map', 'استكشف الخريطة')
                : c.tr('Continue', 'متابعة'),
          ),
        ),
      ]),
      heading: c.tr('Welcome to TaxiGo', 'مرحباً بك في تاكسي غو'),
      nav: false,
      back: () {
        if (page > 0) {
          setState(() => page--);
        } else {
          c.go('/account');
        }
      },
    );
  }
}

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage(this.mode, {super.key});
  final String mode;
  @override
  ConsumerState<AuthPage> createState() => _AuthState();
}

class _AuthState extends ConsumerState<AuthPage> {
  final key = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      pass = TextEditingController();
  bool hidden = true, done = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final signup = widget.mode == 'signup',
        reset = widget.mode == 'forgot',
        j = RiderScope.of(c);
    final heading = signup
        ? c.tr('Create an account', 'إنشاء حساب')
        : reset
        ? c.tr('Reset password', 'استعادة كلمة المرور')
        : c.tr('Welcome back', 'أهلاً بعودتك');
    void submit() {
      if (!key.currentState!.validate()) return;
      final address = email.text.trim().toLowerCase();
      if (reset) {
        setState(() => done = true);
        return;
      }
      if (signup) {
        if (address == 'passenger@example.com' ||
            j.accounts.containsKey(address)) {
          setState(
            () => error = c.tr(
              'This demo account already exists.',
              'هذا الحساب التجريبي موجود بالفعل.',
            ),
          );
          return;
        }
        j.accounts[address] = (name.text.trim(), pass.text);
      }
      final user = j.accounts[address];
      final sample =
          address == 'passenger@example.com' && pass.text == 'TaxiGoDemo1';
      if (!sample && (user == null || user.$2 != pass.text)) {
        setState(
          () => error = c.tr(
            'Check the demo email and password.',
            'تحقق من البريد وكلمة المرور التجريبيين.',
          ),
        );
        return;
      }
      ref
          .read(demoSessionProvider.notifier)
          .open(sample ? c.tr('Demo rider', 'راكب تجريبي') : user!.$1);
      c.go('/');
    }

    return RiderFrame(
      ReadingPane([
        ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: SizedBox(
            height: 116,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: night(c)
                      ? const Color(0xff34332b)
                      : const Color(0xffffebaa),
                ),
                Opacity(
                  opacity: .25,
                  child: Image.asset(
                    'assets/dispatch/atlas-${night(c) ? 'dark' : 'light'}.webp',
                    fit: BoxFit.cover,
                  ),
                ),
                const PositionedDirectional(
                  start: 12,
                  top: 12,
                  child: DemoTag(),
                ),
                PositionedDirectional(
                  end: 10,
                  bottom: 3,
                  child: Image.asset(
                    (signup ? Car.electric : Car.economy).asset,
                    height: 88,
                    width: 160,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        title(heading),
        sub(
          c,
          c.tr(
            'Local demo authentication. Use sample details.',
            'تسجيل تجريبي محلي. استخدم بيانات تجريبية.',
          ),
        ),
        const SizedBox(height: 20),
        Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (signup) ...[
                TextFormField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: c.tr('Display name', 'الاسم الظاهر'),
                  ),
                  validator: (v) => v!.trim().isEmpty
                      ? c.tr('Enter a name', 'أدخل اسماً')
                      : null,
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: c.tr('Email address', 'البريد الإلكتروني'),
                ),
                validator: (v) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v!.trim())
                    ? null
                    : c.tr('Enter a valid email', 'أدخل بريداً صحيحاً'),
              ),
              if (!reset) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: pass,
                  obscureText: hidden,
                  decoration: InputDecoration(
                    labelText: c.tr('Password', 'كلمة المرور'),
                    suffixIcon: IconButton(
                      tooltip: c.tr(
                        'Show or hide password',
                        'عرض أو إخفاء كلمة المرور',
                      ),
                      onPressed: () => setState(() => hidden = !hidden),
                      icon: Icon(
                        hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => v!.length < 8
                      ? c.tr(
                          'Use at least 8 characters',
                          'استخدم ٨ أحرف على الأقل',
                        )
                      : null,
                ),
              ],
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(c).colorScheme.error),
                ),
              if (done)
                Text(
                  c.tr(
                    'Demo reset preview complete. No email was sent. Use the sample account to sign in.',
                    'انتهت معاينة الاستعادة. لم يُرسل بريد. استخدم الحساب التجريبي للدخول.',
                  ),
                ),
              const SizedBox(height: 15),
              FilledButton(
                onPressed: done ? () => c.go('/login') : submit,
                child: Text(
                  reset
                      ? (done
                            ? c.tr('Return to sign in', 'العودة للدخول')
                            : c.tr('Preview reset', 'معاينة الاستعادة'))
                      : signup
                      ? c.tr('Create demo account', 'إنشاء حساب تجريبي')
                      : c.tr('Sign in', 'تسجيل الدخول'),
                ),
              ),
              if (!signup && !reset) ...[
                TextButton(
                  onPressed: () => c.go('/forgot'),
                  child: Text(c.tr('Forgot password?', 'نسيت كلمة المرور؟')),
                ),
                OutlinedButton(
                  onPressed: () {
                    email.text = 'passenger@example.com';
                    pass.text = 'TaxiGoDemo1';
                  },
                  child: Text(
                    c.tr('Fill demo account', 'استخدم بيانات الحساب التجريبي'),
                  ),
                ),
                TextButton(
                  onPressed: () => c.go('/signup'),
                  child: Text(c.tr('Create account', 'إنشاء حساب')),
                ),
              ],
            ],
          ),
        ),
      ]),
      heading: 'TaxiGo',
      nav: false,
      back: () => c.go(reset ? '/login' : '/account'),
    );
  }
}
