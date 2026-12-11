import 'package:farm_expense_mangement_app/models/dairyfarm.dart';
import 'package:farm_expense_mangement_app/screens/feed/feedpage.dart';
import 'package:farm_expense_mangement_app/services/database/dairyfarmDatabase.dart';
import 'package:farm_expense_mangement_app/services/database/taskdatabase.dart';
//import 'package:farm_expense_mangement_app/screens/cattle/animallist1.dart';
import 'package:farm_expense_mangement_app/services/localizationService.dart';
import 'package:farm_expense_mangement_app/services/supabaseService.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../models/tasks.dart';
import '../cattle/grouplist.dart';
import '../milk/milkavgpage.dart';
import '../transaction/transactionpage.dart';
import 'homeUtils.dart';

class HomeAppBar extends StatefulWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(200);
}

class _HomeAppBarState extends State<HomeAppBar>
    with SingleTickerProviderStateMixin {
  final Color myColor = const Color(0xFF39445A);
  late Map<String, dynamic> currentLocalization = {};
  late String languageCode = 'en';
  late String farmId;
  late DbServicesForTask taskDb;
  bool showTasks = false;
  List<Task> _tasks = [];
  int closedTaskCnt = 0;

  @override
  void initState() {
    super.initState();
    taskDb = DbServicesForTask();
  }

  Future<void> fetchTasks(String farmId) async {
    var allTasks = await taskDb.infoFromServerAllTasks(farmId);
    setState(() {
      _tasks = allTasks.map((r) => Task.fromDB(r)).toList();
      closedTaskCnt = _tasks.where((t) => t.taskClosedDate != null).length;
    });
  }

  Widget getListTileForTask(
    int index, {
    required bool value,
    Function(bool?)? onChanged,
  }) {
    bool isTaskClosed = value;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: () {
          if (!isTaskClosed) {
            HomeUtils.navigateBasedOnTaskRelation(
              context,
              _tasks[index].taskRelatedTo ?? '',
              farmId,
              _tasks[index].taskTitle,
            );
          }
        },
        leading: Checkbox(
          value: isTaskClosed,
          onChanged: onChanged,
          checkColor: Colors.white,
          fillColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return Colors.green;
            }
            return Colors.white;
          }),
        ),
        title: Text(
          currentLocalization[_tasks[index].taskDetails] ?? '',
          style: TextStyle(
            fontSize: 12,
            color: isTaskClosed ? Colors.black54 : Colors.black,
          ),
        ),
        subtitle: Text(
          currentLocalization[_tasks[index].taskFrequency] ??
              _tasks[index].taskFrequency,
          style: TextStyle(
            fontSize: 10,
            color: isTaskClosed ? Colors.grey : Colors.blue,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_outlined,
          color: isTaskClosed ? Colors.grey : Colors.blue,
        ),
      ),
    );
  }

  void viewAllTasks(BuildContext context) {
    List<String> selectedTaskIds = [];
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      color: Color.fromRGBO(13, 166, 186, 1),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            currentLocalization['all_tasks'] ?? "All Tasks",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            color: Colors.white,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              taskDb.closeTask(selectedTaskIds);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          return getListTileForTask(
                            index,
                            value: _tasks[index].taskClosedDate != null
                                ? true
                                : selectedTaskIds.contains(
                                    _tasks[index].taskId,
                                  ),
                            onChanged: (bool? checked) {
                              setDialogState(() {
                                if (checked == true) {
                                  selectedTaskIds.add(_tasks[index].taskId);
                                } else {}
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    languageCode = Provider.of<AppData>(context).persistentVariable;
    currentLocalization = Localization().translations[languageCode] ?? {};
    farmId = Provider.of<AppData>(context).farmId;

    fetchTasks(farmId);

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      flexibleSpace: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        child: Stack(
          children: [
            Image.asset(
              'asset/bg.png',
              fit: BoxFit.fill,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
            ),
            _tasks.isNotEmpty
                ? Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(15, 40, 15, 30),
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(1),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  currentLocalization['today_tasks'] ?? 'Tasks',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$closedTaskCnt / ${_tasks.length} ${currentLocalization['completed']}',
                                    style: const TextStyle(
                                      color: Color.fromRGBO(13, 166, 186, 1),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: closedTaskCnt / _tasks.length,
                                minHeight: 5,
                                backgroundColor: const Color(0xFFEEEEEE),
                                color: const Color.fromRGBO(13, 166, 186, 1),
                              ),
                            ),
                            // One task
                            getListTileForTask(
                              0,
                              value: _tasks[0].taskClosedDate != null
                                  ? true
                                  : false,
                              onChanged: (bool? value) async {
                                if (value == true) {
                                  List<String> selectedTasks = [];
                                  selectedTasks.add(_tasks[0].taskId);
                                  await taskDb.closeTask(selectedTasks);
                                  setState(() {});
                                }
                              },
                            ),
                            Flexible(child: const Divider(height: 10)),
                            // View all
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  viewAllTasks(context);
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ), // Change to EdgeInsets.all(8) for custom padding
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: const Icon(Icons.arrow_forward, size: 10),
                                label: Text(
                                  currentLocalization['view_all'] ?? "View All",
                                  style: TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget implements PreferredSizeWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();

  @override
  Size get preferredSize => const Size.fromWidth(300);
}

class _HomePageState extends State<HomePage> {
  late Map<String, dynamic> currentLocalization = {};
  late String languageCode = 'en';
  late String farmId;
  List<DairyFarm> farmsList = [];
  List<Map<String, dynamic>> cattleDashboardValues = [];
  List<Map<String, dynamic>> feedDashboardValues = [];
  List<Map<String, dynamic>> milkDashboardValues = [];
  List<Map<String, dynamic>> transactionDashboardValues = [];

  @override
  void initState() {
    super.initState();
    setState(() {
      _getAllFarms();
      currentLocalization = Localization().translations['en'] ?? {};
      _fetch_dashboard_values();
    });
  }

  Future<void> _getAllFarms() async {
    final uid = SupabaseService.client.auth.currentUser!.id;
    var farms = await DbServicesForDairyFarm().infoFromServerAllFarms(uid);
    setState(() {
      farmsList = farms;
    });
  }

  Future<void> _fetch_dashboard_values() async {
    farmId = Provider.of<AppData>(context, listen: false).farmId;
    List<Future> futures = [];
    futures.add(DbServicesForDairyFarm().getCattleDashboard(farmId));
    futures.add(DbServicesForDairyFarm().getInventoryDashboard(farmId));
    futures.add(DbServicesForDairyFarm().getMilkDashboard(farmId));
    futures.add(DbServicesForDairyFarm().getTransactionDashboard(farmId));
    //.where((r) => (r['type'] == 'income' || r['type'] == 'expenses'))
    //.toList();
    var results = await Future.wait(futures);
    setState(() {
      cattleDashboardValues = results[0];
      feedDashboardValues = results[1];
      milkDashboardValues = results[2];
      transactionDashboardValues = results[3];
    });
  }

  @override
  Widget build(BuildContext context) {
    languageCode = Provider.of<AppData>(context).persistentVariable;
    currentLocalization = Localization().translations[languageCode] ?? {};
    farmId = Provider.of<AppData>(context).farmId;
    Color totalCowsColor = const Color.fromRGBO(
      224,
      191,
      184,
      1.0,
    ); // Green color
    Color milkingCowsColor = const Color.fromRGBO(
      252,
      222,
      172,
      1.0,
    ); // Red color
    Color dryCowsColor = const Color.fromRGBO(88, 148, 120, 1.0); // Blue color
    Color avgMilkPerCowColor = const Color.fromRGBO(
      202,
      217,
      173,
      1.0,
    ); // Yellow color
    return Placeholder(
      strokeWidth: 0,
      color: Colors.white70,
      child: Container(
        height: 600,
        color: Colors.grey[300],
        padding: const EdgeInsets.fromLTRB(16, 5, 16, 16),
        child: Column(
          children: <Widget>[
            Text(
              '𝒹𝒶𝒾𝓇𝓎 𝓈𝒶𝓃𝑔𝓇𝒶𝒽',
              style: TextStyle(
                fontSize: 25, // Adjust the size as needed
                fontWeight: FontWeight.bold,
                color: Colors
                    .black87, // You can choose a color that fits your theme
              ),
            ),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              elevation: 2,
              initialValue: farmId,
              decoration: InputDecoration(
                labelText: currentLocalization['My Farms'],
                labelStyle: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14.0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Color.fromRGBO(240, 255, 255, 1),
              ),
              items: farmsList.map((farm) {
                return DropdownMenuItem<String>(
                  value: farm.farmId,
                  child: Text(farm.farmName),
                );
              }).toList(),
              onChanged: (val) {
                Provider.of<AppData>(context, listen: false).farmId = val!;
                farmId = val;
                _fetch_dashboard_values();
                setState(() {});
              },
            ),
            const SizedBox(
              height: 15,
            ), // Space between the text and the content
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: buildClickableContainer(
                      context,
                      'cattle',
                      'asset/cat.png',
                      totalCowsColor,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            //if (appMode == 'CGM') {
                            return GroupList(farmId: farmId);
                            /*} else {
                          return const AnimalList1();
                        }*/
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: buildClickableContainer(
                      context,
                      'Inventory',
                      'asset/inventory.png',
                      milkingCowsColor,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FeedPage(farmId: farmId),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: buildClickableContainer(
                      context,
                      'transaction',
                      'asset/transact_1.png',
                      dryCowsColor,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TransactionPage(farmId: farmId, showIncome: true),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: buildClickableContainer(
                      context,
                      'Milk Details',
                      'asset/milk.png',
                      avgMilkPerCowColor,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AvgMilkPage(farmId: farmId),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  GestureDetector buildClickableContainer(
    BuildContext context,
    String value,
    String imageUrl,
    Color containerColor,
    Function() onTap,
  ) {
    List<Map<String, dynamic>> valuesToDisplay = [];
    switch (value) {
      case 'cattle':
        valuesToDisplay = cattleDashboardValues;
        break;
      case 'Inventory':
        valuesToDisplay = feedDashboardValues;
        break;
      case 'Milk Details':
        valuesToDisplay = milkDashboardValues;
        break;
      case 'transaction':
        valuesToDisplay = transactionDashboardValues;
        break;
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height:
            MediaQuery.of(context).size.height *
            0.25, // Keep container size the same
        decoration: BoxDecoration(
          color: const Color.fromRGBO(4, 142, 161, 1.0),
          border: Border.all(color: Colors.indigo.shade300, width: 3),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(32),
          ),
          boxShadow: [
            BoxShadow(
              color: containerColor.withValues(alpha: 0.5),
              spreadRadius: 4,
              blurRadius: 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(0),
                  bottomLeft: Radius.circular(0),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Text(
                currentLocalization[value] ?? value,
                maxLines: 1,
                softWrap: true,
                overflow: TextOverflow.visible,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(13, 166, 186, 1),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 5),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(imageUrl),
                        fit: BoxFit.fill,
                      ),
                      color: Colors.white70,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(0),
                        topRight: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(0),
                        topRight: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: ListView.builder(
                      itemCount: valuesToDisplay.length,
                      itemBuilder: (context, index) {
                        String subType = '';
                        String typeValue = '';
                        switch (value) {
                          case 'cattle':
                            subType =
                                currentLocalization[valuesToDisplay[index]['sub_type']
                                    .toLowerCase()];
                            typeValue = valuesToDisplay[index]['value']
                                .toString();
                            break;
                          case 'Inventory':
                            var fcName = valuesToDisplay[index]['sub_type']
                                .replaceAll(RegExp(r'(?<!^)(?=[A-Z])'), ' ');
                            subType = currentLocalization[fcName];
                            typeValue =
                                "${valuesToDisplay[index]['value']} ${currentLocalization['Kg']}";
                            break;
                          case 'Milk Details':
                            subType =
                                currentLocalization[valuesToDisplay[index]['sub_type']] ??
                                'Today';
                            typeValue =
                                "${valuesToDisplay[index]['value']} ${currentLocalization['Litres']}";
                            break;
                          case 'transaction':
                            subType =
                                "${currentLocalization[valuesToDisplay[index]['sub_type']] ?? 'This month'} ${currentLocalization[valuesToDisplay[index]['type']]}";
                            typeValue =
                                "${currentLocalization['rupees']} ${valuesToDisplay[index]['value']}";
                            break;
                        }
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  subType,
                                  maxLines: 2,
                                  softWrap: true,
                                  style: TextStyle(
                                    color: Color.fromRGBO(165, 42, 42, 1),
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                typeValue,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
