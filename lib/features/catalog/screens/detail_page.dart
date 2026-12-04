import 'package:fooddeliveryapp/core/theme/hot_flavour_theme.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fooddeliveryapp/providers/product_detail_provider.dart';
import 'package:fooddeliveryapp/core/services/database.dart';
import 'package:fooddeliveryapp/core/theme/widget_support.dart';
import 'package:random_string/random_string.dart';

class DetailPage extends StatefulWidget {
  String image;
  String price;
  String name;

  String description;
  DetailPage({
    required this.image,
    required this.name,
    required this.price,
    required this.description,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late final ProductDetailProvider _detailProvider;
  TextEditingController addresscontroller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _detailProvider = ProductDetailProvider(int.parse(widget.price));
    _detailProvider.loadCheckoutDetails();
  }

  @override
  void dispose() {
    _detailProvider.dispose();
    addresscontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductDetailProvider>.value(
      value: _detailProvider,
      child: Consumer<ProductDetailProvider>(
        builder: (context, detailState, child) {
          return Scaffold(
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: HotFlavourColors.primary,
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            size: 30.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.0),
                      Center(
                        child: Image.asset(
                          widget.image,
                          height: (MediaQuery.sizeOf(context).height / 3.5).clamp(140.0, 320.0).toDouble(),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: 30.0),
                      Text(widget.name, style: AppWidget.HeadlineTextField()),
                      Text(
                        "\$" + widget.price,
                        style: AppWidget.priceTextFieldStyle(),
                      ),
                      SizedBox(height: 20.0),

                      Padding(
                        padding: EdgeInsets.only(right: 10.0),
                        child: Text(widget.description),
                      ),
                      SizedBox(height: 30.0),
                      Text("Quantity", style: AppWidget.priceTextFieldStyle()),

                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              detailState.increment();
                            },

                            child: Material(
                              elevation: 3.0,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: HotFlavourColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 30.0,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 20.0),
                          Text(
                            detailState.quantity.toString(),
                            style: AppWidget.HeadlineTextField(),
                          ),
                          SizedBox(width: 20.0),
                          GestureDetector(
                            onTap: () {
                              if (detailState.quantity > 1) {
                                detailState.decrement();
                              }
                            },

                            child: Material(
                              elevation: 3.0,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: HotFlavourColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.remove,
                                  color: Colors.white,
                                  size: 30.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (detailState.address != null && detailState.address!.trim().isNotEmpty)
                        TextButton.icon(
                          onPressed: detailState.isOrdering ? null : openBox,
                          icon: const Icon(Icons.location_on_outlined),
                          label: Text(detailState.address!, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                      SizedBox(height: 40.0),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: Material(
                            elevation: 3.0,
                            borderRadius: BorderRadius.circular(20),

                            child: Container(
                              height: 60,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: HotFlavourColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  "\$" + detailState.totalPrice.toString(),
                                  style: AppWidget.BoldWhiteTextFieldStyle(),
                                ),
                              ),
                            ),
                          )),
                          SizedBox(width: 12.0),
                          Expanded(flex: 2, child: GestureDetector(
                            onTap: () async {
                              if (detailState.isLoading || detailState.isOrdering) return;
                              if (detailState.error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(detailState.error!)));
                                return;
                              }
                              final address = detailState.address;
                              if (address == null || address.trim().isEmpty) {
                                openBox();
                                return;
                              }
                              detailState.setOrdering(true);
                              try {
                                final orderId = randomAlphaNumeric(10);
                                final userOrderMap = <String, dynamic>{
                                  'Name': detailState.name,
                                  'Id': detailState.id,
                                  'Quantity': detailState.quantity.toString(),
                                  'Total': detailState.totalPrice.toString(),
                                  'Email': detailState.email,
                                  'FoodName': widget.name,
                                  'FoodImage': widget.image,
                                  'OrderId': orderId,
                                  'Status': 'Pending',
                                  'Address': address,
                                  'Timestamp': FieldValue.serverTimestamp(),
                                };
                                await DataBaseMethods().placeOrder(detailState.id!, orderId, userOrderMap);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Order Placed Successfully')));
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.toString())));
                              } finally {
                                detailState.setOrdering(false);
                              }
                            },
                            child: Material(
                              elevation: 3.0,
                              borderRadius: BorderRadius.circular(20),

                              child: Container(
                                height: 70,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text(
                                    "Order Now",
                                    style: AppWidget.WhiteTextFieldStyle(),
                                  ),
                                ),
                              ),
                            ),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ))),
            ),
          );
        },
      ),
    );
  }

  Future openBox() {
    addresscontroller.text = _detailProvider.address ?? '';
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: SingleChildScrollView(
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.cancel),
                    ),
                    SizedBox(width: 12.0),
                    Expanded(child: Text(
                      "Add the Address",
                      style: TextStyle(
                        color: HotFlavourColors.deepRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    )),
                  ],
                ),
                SizedBox(height: 20.0),
                Text("Add Address"),
                SizedBox(height: 10.0),

                Container(
                  decoration: BoxDecoration(
                    color: HotFlavourColors.cream,
                    border: Border.all(
                      color: HotFlavourColors.primary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: TextField(
                    controller: addresscontroller,
                    decoration: const InputDecoration(
                      hintText: "Address",
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),

                SizedBox(height: 20.0),
                GestureDetector(
                  onTap: () async {
                    if (addresscontroller.text.trim().isEmpty) {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text(
                              "Warning",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            content: Text("Please enter your address."),
                            actions: [
                              TextButton(
                                child: Text("OK"),
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          );
                        },
                      );
                      return;
                    }
                    try {
                      await _detailProvider.updateAddress(addresscontroller.text.trim());
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  },
                  child: Center(
                    child: Container(
                      width: 100,
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: HotFlavourColors.deepRed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          "Add",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
