import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:thaijourney/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:thaijourney/constant/constant.dart';
import 'package:thaijourney/constant/themeprovider.dart';
import 'package:thaijourney/page/account/sub_page/account_appearance.dart';
import 'package:thaijourney/page/account/sub_page/account_privacy.dart';
import 'package:thaijourney/util/transition_route.dart';

import 'logout/logout_sesssions.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late Stream<DatabaseEvent> _userStream;
  final LogoutSession _logoutSession = LogoutSession();

  @override
  void initState() {
    super.initState();
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _userStream =
          FirebaseDatabase.instance.ref().child('users/${user.uid}').onValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var isDarkMode = themeProvider.isDarkMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeProvider.getTheme,
      home: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.settings,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: SizeConfig.height(3.2),
                  fontFamily: "ThaiFont",
                ),
              ),
              // Language switch
              Row(
                children: [
                  Text('EN',
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      )),
                  Switch(
                    value: themeProvider.locale.languageCode == 'th',
                    onChanged: (bool value) {
                      themeProvider.setLocale(
                        value ? const Locale('th') : const Locale('en'),
                      );
                    },
                    activeThumbColor: Colors.orange,
                  ),
                  Text('TH',
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ),
            ],
          ),
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Padding(
          padding: EdgeInsets.all(SizeConfig.height(1)),
          child: ListView(
            children: [
              // user card
              StreamBuilder<DatabaseEvent>(
                  stream: _userStream,
                  builder: (context, snapshot) {
                    return Card(
                      color: Colors.orange,
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundImage: AssetImage('assets/profilpic.jpg'),
                        ),
                        title: const Text('Sun Mei'),
                        subtitle: const Text('sunmei_987@gmail.com'),
                        trailing: const Icon(Icons.nordic_walking_rounded),
                      ),
                    );
                  }),
              _SettingsGroup(
                children: [
                  _SettingsItem(
                    onTap: () {
                      Navigator.push(
                          context, SlideRoute(page: AppearancePage()));
                    },
                    icons: CupertinoIcons.pencil_outline,
                    title: AppLocalizations.of(context)!.appearance,
                    titleMaxLine: 1,
                    subtitleMaxLine: 1,
                    titleStyle: TextStyle(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      fontSize: SizeConfig.height(2.2),
                    ),
                  ),
                  _SettingsItem(
                    onTap: () {
                      Navigator.push(context, SlideRoute(page: PrivacyPage()));
                    },
                    icons: Icons.fingerprint,
                    title: AppLocalizations.of(context)!.privacy,
                    subtitleMaxLine: 1,
                    titleStyle: TextStyle(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      fontSize: SizeConfig.height(2.2),
                    ),
                  ),
                  _SettingsItem(
                    onTap: () {},
                    icons: Icons.dark_mode_rounded,
                    title: AppLocalizations.of(context)!.darkMode,
                    titleStyle: TextStyle(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      fontSize: SizeConfig.height(2.2),
                    ),
                    trailing: Switch.adaptive(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme();
                      },
                    ),
                  ),
                ],
              ),
              _SettingsGroup(
                children: [
                  _SettingsItem(
                    onTap: () {},
                    icons: Icons.info_rounded,
                    title: AppLocalizations.of(context)!.about,
                    subtitle: AppLocalizations.of(context)!.des_about,
                    titleStyle: TextStyle(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      fontSize: SizeConfig.height(2.2),
                    ),
                  ),
                ],
              ),
              // You can add a settings title
              _SettingsGroup(
                title: AppLocalizations.of(context)!.account,
                titleStyle: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                  fontSize: SizeConfig.height(2.2),
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  _SettingsItem(
                    onTap: () =>
                        _logoutSession.showSignOutConfirmationDialog(context),
                    icons: Icons.exit_to_app_rounded,
                    title: AppLocalizations.of(context)!.signOut,
                    titleStyle: TextStyle(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      fontSize: SizeConfig.height(2.2),
                    ),
                  ),
                  _SettingsItem(
                    onTap: () {},
                    icons: CupertinoIcons.delete_solid,
                    title: AppLocalizations.of(context)!.deleteAccount,
                    titleStyle: TextStyle(
                      color: Colors.red,
                      letterSpacing: 0,
                      fontWeight: FontWeight.bold,
                      fontSize: SizeConfig.height(2.2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String? title;
  final TextStyle? titleStyle;
  final List<Widget> children;

  const _SettingsGroup({this.title, this.titleStyle, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(title!, style: titleStyle),
          ),
          Card(child: Column(children: children)),
        ],
      );
}

class _SettingsItem extends StatelessWidget {
  final VoidCallback? onTap;
  final IconData icons;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final TextStyle? titleStyle;

  const _SettingsItem({
    this.onTap,
    required this.icons,
    required this.title,
    this.subtitle,
    this.trailing,
    this.titleStyle,
    int? titleMaxLine,
    int? subtitleMaxLine,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icons),
        title: Text(title, style: titleStyle),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: trailing,
        onTap: onTap,
      );
}
