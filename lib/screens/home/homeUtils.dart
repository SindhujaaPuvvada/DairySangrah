import 'package:farm_expense_mangement_app/screens/cattle/animallist1.dart';
import 'package:farm_expense_mangement_app/screens/cattle/grouplist.dart';
import 'package:farm_expense_mangement_app/screens/milk/milkavgpage.dart';
import 'package:farm_expense_mangement_app/screens/transaction/expenses.dart';
import 'package:farm_expense_mangement_app/screens/transaction/transactionpage.dart';
import 'package:farm_expense_mangement_app/screens/wrappers/wrapperhome.dart';
import 'package:flutter/material.dart';
import 'package:farm_expense_mangement_app/screens/feed/feedpage.dart';

class HomeUtils {
  static void navigateBasedOnTaskRelation(
    BuildContext context,
    String taskRelation,
    String farmId,
    String taskTitle,
  ) {
    switch (taskRelation) {
      case 'Milk':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddMilkDataPage(farmId: farmId),
          ),
        );
        break;

      case 'Inventory':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FeedPage(farmId: farmId)),
        );
        break;

      case 'Transactions':
        if (taskTitle.contains('feed_exp')) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddExpenses(onSubmit: () {}, farmId: farmId),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  TransactionPage(showIncome: true, farmId: farmId),
            ),
          );
        }
        break;

      case 'Cattle':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => GroupList(farmId: farmId)),
        );
        break;

      case 'Notifications':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WrapperHomePage(index: 3, farmId: farmId),
          ),
        );
        break;

      case 'Reports':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WrapperHomePage(index: 4, farmId: farmId),
          ),
        );
        break;

      case 'Analysis':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WrapperHomePage(index: 5, farmId: farmId),
          ),
        );
        break;
    }
  }

  static Widget buildFloatingActionButton({
    required String heroTag,
    required String label,
    required IconData icon,
    required void Function() onPressed,
    required Color color,
  }) {
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed,
      backgroundColor: Colors.white,
      elevation: 0,
      child: Column(
        children: [
          Icon(icon, size: 30, color: color),
          Text(label,
          style: TextStyle(color: Colors.black87,fontSize: 10),),
        ],
      ),
    );
  }
}
