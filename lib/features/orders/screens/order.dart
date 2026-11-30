import 'package:fooddeliveryapp/core/theme/hot_flavour_theme.dart';
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import 'package:provider/provider.dart';
import 'package:fooddeliveryapp/providers/order_action_provider.dart';
import "package:fooddeliveryapp/core/services/database.dart";
import "package:fooddeliveryapp/core/services/shared_pref.dart";
import "package:fooddeliveryapp/core/theme/widget_support.dart";
import "package:intl/intl.dart";

class Order extends StatefulWidget {
  const Order({super.key});

  @override
  State<Order> createState() => _OrderState();
}

class _OrderState extends State<Order> {
  final OrderActionProvider _orderActionProvider = OrderActionProvider();

  @override
  void initState() {
    super.initState();
    _orderActionProvider.loadOrders();
  }

  Future<void> cancelOrder(DocumentSnapshot ds) async {
    if (_orderActionProvider.isCancelling || ds['Status'] == "Cancelled") return;
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Cancel Order"),
        content: Text(
          "Are you sure you want to cancel this order\n\nRs ${ds['Total']} will be refunded to your wallet",
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("No"),
          ),

          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Yes"),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    _orderActionProvider.setCancelling(true);

    try {
      String userId = ds["Id"];
      String orderId = ds["OrderId"];
      int refundAmount = int.parse(ds["Total"].toString());

      QuerySnapshot userData = await DataBaseMethods().getUserWalletbyemail(
        ds["Email"],
      );

      int currentWallet = int.parse(userData.docs.first["Wallet"].toString());
      int newWallet = currentWallet + refundAmount;

      await DataBaseMethods().updateUserWallet(newWallet.toString(), userId);

      await DataBaseMethods().cancelUserOrder(userId, orderId);
      await DataBaseMethods().cancelAdminOrder(orderId);

      await DataBaseMethods.addUserTransaction({
        "Amount": refundAmount.toString(),
        "Type": "Refund",
        "Date": DateFormat("dd-MMM-yyyy").format(DateTime.now()),
        "Timestamp": FieldValue.serverTimestamp(),
      }, userId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Order cancelled. Rs $refundAmount refunded to wallet.",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Something went wrong: $e"),
        ),
      );
    } finally {
      if (mounted) {
        _orderActionProvider.setCancelling(false);
      }
    }
  }

  Widget allOrders(OrderActionProvider provider) {
    return StreamBuilder(
      stream: provider.ordersStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: snapshot.data.docs.length,

                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];

                  return Container(
                    margin: EdgeInsets.only(
                      left: 20.0,
                      right: 20.0,
                      bottom: 20.0,
                    ),

                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                      child: Container(
                        margin: EdgeInsets.only(left: 20.0, right: 20.0),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),

                        child: Column(
                          children: [
                            SizedBox(height: 5.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: HotFlavourColors.primary,
                                ),
                                SizedBox(width: 10.0),
                                Flexible(child: Text(
                                  ds['Address'],
                                  style: AppWidget.SimpleTextField(),
                                )),
                              ],
                            ),
                            Divider(),
                            Row(
                              children: [
                                Image.asset(
                                  ds['FoodImage'],
                                  height: (MediaQuery.sizeOf(context).width * 0.23).clamp(64.0, 120.0).toDouble(),
                                  width: (MediaQuery.sizeOf(context).width * 0.23).clamp(64.0, 120.0).toDouble(),
                                  fit: BoxFit.cover,
                                ),
                                SizedBox(width: 12.0),
                                Expanded(child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      ds['FoodName'],
                                      style: AppWidget.boldTextFieldStyle(),
                                    ),

                                    SizedBox(height: 10.0),
                                    Wrap(
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.format_list_numbered,
                                          color: HotFlavourColors.primary,
                                        ),
                                        SizedBox(width: 10.0),
                                        Text(
                                          ds['Quantity'],
                                          style: AppWidget.boldTextFieldStyle(),
                                        ),
                                        SizedBox(width: 10.0),

                                        Icon(
                                          Icons.monetization_on,
                                          color: HotFlavourColors.primary,
                                        ),
                                        SizedBox(width: 10.0),
                                        Text(
                                          ds["Total"],
                                          style: AppWidget.boldTextFieldStyle(),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 5.0),

                                    Text(
                                      ds['Status'] + "!",
                                      style: TextStyle(
                                        color: HotFlavourColors.primary,
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    if (ds["Status"] == "Pending")
                                      GestureDetector(
                                        onTap: provider.isCancelling
                                            ? null
                                            : () => cancelOrder(ds),
                                        child: Container(
                                          constraints: const BoxConstraints(maxWidth: 125),
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: Colors.black,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              provider.isCancelling
                                                  ? "Cancelling..."
                                                  : "Cancel",
                                              style:
                                                  AppWidget.WhiteTextFieldStyle(),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              )
            : Container();
      },
    );
  }

  @override
  void dispose() {
    _orderActionProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrderActionProvider>.value(
      value: _orderActionProvider,
      child: Consumer<OrderActionProvider>(
        builder: (context, orderState, child) {
          return Scaffold(
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Container(
                margin: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Orders", style: AppWidget.HeadlineTextField()),
                      ],
                    ),
                    SizedBox(height: 10),
                    Expanded(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: HotFlavourColors.cream,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),

                        child: Column(
                          children: [
                            SizedBox(height: 20),
                            Expanded(
                              child: orderState.isLoading
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : orderState.error != null
                                  ? Center(child: Text(orderState.error!))
                                  : allOrders(orderState),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ))),
            ),
          );
        },
      ),
    );
  }
}
