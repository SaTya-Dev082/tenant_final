import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentMethodView extends StatelessWidget {
  const PaymentMethodView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Payment Methods",
          style: TextStyle(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_outlined, size: 25, color: Colors.black),
        ),
      ),
      body: Column(
        spacing: 10,
        children: [
          buildCard(
            onTap: () {
              print("ABA");
            },
            image: "assets/images/aba.png",
            title: "ABA KHQR",
            subTitle: "បង់លុយជាមួយអេបីអេ",
            height: 50,
          ),
          buildCard(
            onTap: () {
              print("ACLEDA");
            },
            image: "assets/images/acleda.png",
            title: "ACLEDA",
            subTitle: "បង់លុយជាមួយអេស៊ីលីដា",
            height: 50,
          ),

          buildCard(
            onTap: () {
              print("Master Card");
            },
            image: "assets/images/mastercard.png",
            title: "Master Card",
            subTitle: "បង់លុយជាមួយម៉ាស្ទ័រកាត",
            height: 50,
          ),
        ],
      ),
    );
  }

  buildCard({
    required String image,
    required String title,
    required String subTitle,
    required Function onTap,
    double height = 50,
    double width = 70,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.grey.shade200,
        onTap: () {
          onTap();
        },
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.asset(
              image,
              fit: BoxFit.cover,
              height: height,
              width: width,
            ),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subTitle,
          style: TextStyle(
            fontSize: 18,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
