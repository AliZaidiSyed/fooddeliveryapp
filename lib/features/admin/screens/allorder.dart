import 'package:fooddeliveryapp/core/theme/hot_flavour_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fooddeliveryapp/providers/admin_orders_provider.dart';
import 'package:fooddeliveryapp/core/services/database.dart';
import 'package:fooddeliveryapp/core/theme/widget_support.dart';

class Allorder extends StatefulWidget {
  const Allorder({super.key});

  @override
  State<Allorder> createState() => _AllorderState();
}

class _AllorderState extends State<Allorder> {
  Widget allOrders(AdminOrdersProvider provider) {
    if (provider.isLoading)
      return Center(child: CircularProgressIndicator());
    if (provider.error != null)
      return Center(child: Text(provider.error!));
    return StreamBuilder(
      stream: provider.orders,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasError
            ? Center(child: Text('Unable to load data: ${snapshot.error}'))
            : snapshot.hasData
            ? ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: snapshot.data.docs.length,

                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];
                  return Container(
                    margin: EdgeInsets.only(
                      left: MediaQuery.of(context).size.width * 0.04,
                      right: MediaQuery.of(context).size.width * 0.04,
                      bottom: 15.0,
                    ),

                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                      child: Container(
                        margin: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.04,
                          right: MediaQuery.of(context).size.width * 0.04,
                        ),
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
                                  height:
                                      (MediaQuery.sizeOf(context).width * 0.24).clamp(64.0, 120.0).toDouble(),
                                  width:
                                      (MediaQuery.sizeOf(context).width * 0.24).clamp(64.0, 120.0).toDouble(),

                                  fit: BoxFit.contain,
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.03,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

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
                                            style:
                                                AppWidget.boldTextFieldStyle(),
                                          ),
                                          SizedBox(width: 10.0),

                                          Icon(
                                            Icons.monetization_on,
                                            color: HotFlavourColors.primary,
                                          ),
                                          SizedBox(width: 10.0),
                                          Text(
                                            ds["Total"],
                                            style:
                                                AppWidget.boldTextFieldStyle(),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.person,
                                            color: HotFlavourColors.primary,
                                          ),
                                          SizedBox(width: 10.0),
                                          Expanded(
                                            child: Text(
                                              ds["Name"],
                                              style:
                                                  AppWidget.SimpleTextField(),
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: 5.0),

                                      Row(
                                        children: [
                                          Icon(
                                            Icons.email_outlined,
                                            color: HotFlavourColors.primary,
                                          ),
                                          SizedBox(width: 10.0),
                                          Expanded(
                                            child: Text(
                                              ds["Email"],
                                              style:
                                                  AppWidget.SimpleTextField(),
                                            ),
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
                                      SizedBox(height: 5.0),
                                      GestureDetector(
                                        onTap: () async {
                                          try {
                                            await DataBaseMethods().deliverOrder(ds['Id'].toString(), ds.id);
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                                          }
                                        },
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
                                              "Delivered",
                                              style:
                                                  AppWidget.WhiteTextFieldStyle(),
                                            ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(height: 10.0),
                                    ],
                                  ),
                                ),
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
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminOrdersProvider>(
      create: (_) => AdminOrdersProvider()..loadOrders(),
      child: Consumer<AdminOrdersProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Container(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: HotFlavourColors.primary,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 16,
                          ),
                          Expanded(child: Text(
                            "All Orders",
                            style: AppWidget.HeadlineTextField(),
                          )),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.0),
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
                            Expanded(child: allOrders(provider)),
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
