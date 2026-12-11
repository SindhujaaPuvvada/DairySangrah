import 'package:cloud_functions/cloud_functions.dart';
import 'package:farm_expense_mangement_app/logging.dart';
import 'package:farm_expense_mangement_app/main.dart';
import 'package:farm_expense_mangement_app/models/dairyfarm.dart';
import 'package:farm_expense_mangement_app/models/user.dart';
import 'package:farm_expense_mangement_app/screens/authenticate/language.dart';
import 'package:farm_expense_mangement_app/screens/authenticate/registerNewFarm.dart';
import 'package:farm_expense_mangement_app/screens/authenticate/showfarms.dart';
import 'package:farm_expense_mangement_app/screens/home/settingspage.dart';
import 'package:farm_expense_mangement_app/services/database/dairyfarmDatabase.dart';
import 'package:farm_expense_mangement_app/services/database/dairyfarmuserDatabase.dart';
import 'package:farm_expense_mangement_app/services/localizationService.dart';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../../services/database/userdatabase.dart';
import '../../services/supabaseService.dart';
import '../../shared/constants.dart';
import '../authenticate/authUtils.dart';
import '../wrappers/wrapperhome.dart';
import 'contactuspage.dart';

class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  ProfileAppBar({super.key});

  final Color myColor = const Color(0xFF39445A);
  final log = logger(ProfileAppBar);

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> currentLocalization = {};
    String languageCode = 'en';

    languageCode = Provider.of<AppData>(context).persistentVariable;

    currentLocalization = Localization().translations[languageCode] ?? {};

    return AppBar(
      leading:
      PopupMenuButton<String>(
        position: PopupMenuPosition.under,
        icon: const Icon(Icons.more_vert, color: Colors.white,),
        onSelected: (value) {
          switch (value) {
            case 'register_farm':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RegisterFarm()),
              );
              break;

            case 'show_farms':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ShowFarmsPage()),
              );
              break;

            case 'settings':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsPage()),
              );
              break;

            case 'contactus':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ContactUsPage()),
              );
              break;
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'show_farms',
            child: Text(currentLocalization['My Farms']??'My Farms' ),
          ),
          PopupMenuItem(
            value: 'register_farm',
            child: Text(currentLocalization['Register a New Farm']??'Register New Farm'),
          ),
          PopupMenuItem(
            value: 'settings',
            child: Text(currentLocalization['Settings'] ?? 'Settings'),
          ),
          PopupMenuItem(
            value: 'contactus',
            child: Text(currentLocalization['ContactUs'] ?? 'Contact Us'),
          ),
        ],
      ),
      centerTitle: true,
      title: Text(
        currentLocalization['Profile'] ?? '',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color.fromRGBO(13, 166, 186, 0.9),
      actions: [
        MenuBar(
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll<Color>(
              Color.fromRGBO(13, 166, 186, 1),
            ),
            elevation: WidgetStatePropertyAll<double>(1.0),
          ),
          children: [
            SubmenuButton(
              menuChildren: [
                MenuItemButton(
                  onPressed: () {
                    SupabaseService.client.auth.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => SignUpPage()),
                      (Route<dynamic> route) => false,
                    );
                  },
                  child: Text(currentLocalization['Log out'] ?? ''),
                ),
                SubmenuButton(
                  menuChildren: [
                    MenuItemButton(
                      child: Text(currentLocalization['Delete Farms'] ?? ''),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AuthUtils.buildAlertDialog(
                              title: currentLocalization["Are you Sure?"] ?? '',
                              content:
                                  currentLocalization['Delete Farms Content'] ??
                                  '',
                              opt1: currentLocalization['yes'] ?? '',
                              onPressedOpt1: () async {
                                try {
                                  bool isDeleting = true;
                                  if (isDeleting) {
                                    final snackBar = SnackBar(
                                      backgroundColor: Colors.redAccent,
                                      content: Text(
                                        currentLocalization['data_del_msg'] ??
                                            'Please wait!',
                                      ),
                                      duration: Duration(minutes: 1),
                                    );
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(snackBar);
                                  }
                                  await SupabaseService.client.functions.invoke('delete_all_farms');
                                  isDeleting = false;
                                  log.i(
                                    'Completed Sucessfully!',
                                    time: DateTime.now(),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).hideCurrentSnackBar();
                                    SupabaseService.client.auth.signOut();
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => SignUpPage(),
                                      ),
                                    );
                                  }
                                } catch (error) {
                                  log.e(
                                    'Encountered error',
                                    time: DateTime.now(),
                                    error: error.toString(),
                                  );
                                }
                              },
                              opt2: currentLocalization['cancel'] ?? '',
                              onPressedOpt2: () {
                                Navigator.pop(context);
                              },
                            );
                          },
                        );
                      },
                    ),
                    MenuItemButton(
                      child: Text(currentLocalization['Delete Account'] ?? ''),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AuthUtils.buildAlertDialog(
                              title: currentLocalization["Are you Sure?"] ?? '',
                              content:
                                  currentLocalization['Delete Account Content'] ??
                                  '',
                              opt1: currentLocalization['delete'] ?? '',
                              onPressedOpt1: () async {
                                SupabaseService.client.functions.invoke('delete_account')
                                    .then((val) async {
                                      if (context.mounted) {
                                        Navigator.of(
                                          context,
                                        ).pushAndRemoveUntil(
                                          MaterialPageRoute(
                                            builder: (context) => SignUpPage(),
                                          ),
                                          (Route<dynamic> route) => false,
                                        );
                                      }
                                    })
                                    .catchError((e) {
                                      if (e.code == 'requires-recent-login') {
                                        if (context.mounted) {
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return AuthUtils.buildAlertDialog(
                                                title:
                                                    currentLocalization['requires recent login'] ??
                                                    '',
                                                content:
                                                    currentLocalization['re_login content'] ??
                                                    '',
                                                opt1:
                                                    currentLocalization['re-login'] ??
                                                    '',
                                                onPressedOpt1: () {
                                                  SupabaseService.client.auth
                                                      .signOut();
                                                  Navigator.of(
                                                    context,
                                                  ).pushAndRemoveUntil(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          SignUpPage(),
                                                    ),
                                                    (Route<dynamic> route) =>
                                                        false,
                                                  );
                                                },
                                                opt2:
                                                    currentLocalization['cancel'] ??
                                                    '',
                                                onPressedOpt2: () {
                                                  Navigator.pop(context);
                                                  Navigator.pop(context);
                                                },
                                              );
                                            },
                                          );
                                        }
                                      } else {
                                        log.e(
                                          'Encountered error',
                                          time: DateTime.now(),
                                          error: e.toString(),
                                        );
                                      }
                                    });
                              },
                              opt2: currentLocalization['cancel'] ?? '',
                              onPressedOpt2: () => Navigator.pop(context),
                            );
                          },
                        );
                      },
                    ),
                  ],
                  child: Text(currentLocalization['More Options'] ?? ''),
                ),
              ],
              child: const Icon(Icons.logout, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class ProfilePage extends StatefulWidget implements PreferredSizeWidget {
  final String farmId;
  const ProfilePage({super.key, required this.farmId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();

  @override
  Size get preferredSize => throw UnimplementedError();
}

class _ProfilePageState extends State<ProfilePage> {
  late Map<String, dynamic> currentLocalization = {};
  late String languageCode = 'en';
  late String appVersion;
  late String appBuildNumber;
  late String farmId;

  final uid = SupabaseService.client.auth.currentUser!.id;
  late final Future<void>? _futureController;

  late DbServicesForDairyFarm farmDb;
  late DbServicesForUser userDb;
  late User userData;
  late DairyFarm dFarm;
  late DairyFarmUser dFarmUser;
  late DbServicesForDairyFarmUser farmUserDb;

  @override
  void initState() {
    super.initState();
    farmUserDb = DbServicesForDairyFarmUser();

    setState(() {
      _futureController = _fetchData(uid, widget.farmId);
    });
  }

  Future<void> _fetchData(String uid, String farmId) async {
    userDb = DbServicesForUser();
    farmDb = DbServicesForDairyFarm();
    Map<String, dynamic>? data;
    DairyFarm fData;
    PackageInfo packageInfo;
    (packageInfo, data, fData) = await (
      PackageInfo.fromPlatform(),
      userDb.infoFromServer(uid),
      farmDb.infoFromServer(farmId),
    ).wait;
    if (data != null) {
      userData = User.fromDB(data);
    }
    dFarm = fData;
    appVersion = packageInfo.version;
    appBuildNumber = packageInfo.buildNumber;
  }

  @override
  Widget build(BuildContext context) {
    languageCode = Provider.of<AppData>(context).persistentVariable;
    farmId = Provider.of<AppData>(context).farmId;

    currentLocalization = Localization().translations[languageCode] ?? {};

    return FutureBuilder(
      future: _futureController,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.white,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.connectionState == ConnectionState.done) {
          return Padding(
            padding: const EdgeInsets.all(0),
            child: Column(
              // mainAxisAlignment: MainAxisAlignment.center,
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(13, 166, 186, 0.9),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.0),
                      bottomRight: Radius.circular(20.0),
                    ),
                  ),
                  height: 165,
                  width: double.infinity,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 35),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${currentLocalization['My Name']}:',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            userData.userName.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Center(
                  child: Text(
                    "${currentLocalization['app_version'] ?? ''}: $appVersion ($appBuildNumber)",
                  ),
                ),
                const SizedBox(height: 25),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12.0, 0, 12, 0),
                          child: Container(
                            color: Colors.blueGrey[100],
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                8.0,
                                18,
                                8,
                                18,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      const SizedBox(
                                        child: Icon(
                                          Icons.home,
                                          color: Color.fromRGBO(
                                            13,
                                            166,
                                            186,
                                            1,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          currentLocalization["Farm Name"] ??
                                              '',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 40),
                                      Text(
                                        dFarm.farmName,
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 25),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        color: Color.fromRGBO(13, 166, 186, 1),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          currentLocalization["Owner Name"] ??
                                              '',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 40),
                                      Expanded(
                                        child: Text(
                                          dFarm.ownerName.toString(),
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 25),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.phone,
                                        color: Color.fromRGBO(13, 166, 186, 1),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          currentLocalization["Phone No."] ??
                                              '',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 40),
                                      Expanded(
                                        child: Text(
                                          userData.phoneNumber,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 25),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_pin,
                                        color: Color.fromRGBO(13, 166, 186, 1),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          currentLocalization["Farm Address"] ??
                                              '',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 40),
                                      Expanded(
                                        child: Text(
                                          dFarm.address,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 25),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.language,
                                        color: Color.fromRGBO(13, 166, 186, 1),
                                      ),
                                      const SizedBox(width: 16),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          currentLocalization["Preferred Language"] ??
                                              'Preferred Language',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 40),
                                      Expanded(
                                        child: Text(
                                          langCodeMap[userData
                                                  .chosenLanguage] ??
                                              userData.chosenLanguage,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 25),
                                  /*Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Color.fromRGBO(13, 166, 186, 1),
                                      ),
                                      const SizedBox(
                                        width: 16,
                                      ),
                                      SizedBox(
                                          width: 120,
                                          child: Text(
                                            currentLocalization["App Mode"] ??
                                                'App Mode',
                                            style: TextStyle(fontSize: 18),
                                          )),
                                      const SizedBox(
                                        width: 40,
                                      ),
                                      Expanded(
                                          child: Text(
                                        currentLocalization[farmUser.appMode] ??
                                            farmUser.appMode,
                                        style: const TextStyle(fontSize: 18),
                                      )),
                                    ],
                                  ),*/
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(
                              13,
                              166,
                              186,
                              0.9,
                            ),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfileEditPage(
                                  userData: userData,
                                  farmData: dFarm,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            currentLocalization['Edit Profile'] ?? '',
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: Text(currentLocalization['Error in Fetch'] ?? ''),
          );
        }
      },
    );
  }
}

class ProfileEditPage extends StatefulWidget {
  final User userData;
  final DairyFarm farmData;
  const ProfileEditPage({
    super.key,
    required this.userData,
    required this.farmData,
  });

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final uid = SupabaseService.client.auth.currentUser!.id;

  late Map<String, dynamic> currentLocalization = {};
  late String languageCode = 'en';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _controllerName = TextEditingController();
  final _controllerUserName = TextEditingController();
  final _controllerPhone = TextEditingController();
  final _controllerAddress = TextEditingController();
  late String _selectedLanguage;
  //late String _selectedAppMode;

  @override
  void initState() {
    super.initState();
    _controllerName.text = widget.farmData.farmName;
    _controllerUserName.text = widget.userData.userName;
    _controllerAddress.text = widget.farmData.address;
    _controllerPhone.text = widget.userData.phoneNumber;
    _selectedLanguage = widget.userData.chosenLanguage;
    //_selectedAppMode = widget.farmUser.appMode;
  }

  @override
  Widget build(BuildContext context) {
    languageCode = Provider.of<AppData>(context).persistentVariable;

    currentLocalization = Localization().translations[languageCode] ?? {};

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(13, 166, 186, 0.9),
        title: Text(
          currentLocalization['Edit Profile'] ?? '',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20.0, 40, 20, 20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _controllerUserName,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelText: currentLocalization['My Name'] ?? '',
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: _controllerName,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelText: currentLocalization['Farm Name'] ?? '',
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                readOnly: true,
                controller: _controllerPhone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelText: currentLocalization['Phone No.'] ?? '',
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: _controllerAddress,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelText: currentLocalization['Farm Address'] ?? '',
                ),
              ),
              const SizedBox(height: 25),
              DropdownButtonFormField<String>(
                initialValue: _selectedLanguage,
                decoration: InputDecoration(
                  labelText: currentLocalization["Preferred Language"] ?? '',
                  labelStyle: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 12.0,
                  ),
                ),
                items: langCodeMap.entries.map((lang) {
                  return DropdownMenuItem<String>(
                    value: lang.key,
                    child: Text(lang.value),
                  );
                }).toList(),
                onChanged: (val) => (_selectedLanguage = val!),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(13, 166, 186, 0.9),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final db = DbServicesForUser();
                  final fdb = DbServicesForDairyFarm();
                  db.updateToServerUserInfo(
                    widget.userData.userId,
                    _controllerUserName.text,
                    _selectedLanguage,
                  );
                  fdb.updateToServerFarm(
                    widget.farmData.farmId!,
                    _controllerName.text,
                    _controllerAddress.text,
                  );
                  Provider.of<AppData>(context, listen: false).persistentVariable = _selectedLanguage;
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WrapperHomePage(),
                    ),
                  );
                },
                child: Text(
                  currentLocalization['Save Changes'] ?? '',
                  style: TextStyle(fontSize: 17, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const ProfileInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
