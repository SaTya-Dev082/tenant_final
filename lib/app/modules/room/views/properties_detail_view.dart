import 'package:flutter/material.dart';

class PropertiesDetailView extends StatelessWidget {
  const PropertiesDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Properties Detail"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Card(
          child: Container(
            height: 240,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 15.0,
                horizontal: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8.2,
                children: [
                  _buildRow(title: "Room Rent", price: 100.00),
                  _buildRow(title: "Water", price: 15),
                  _buildRow(title: "Electricity", price: 20),
                  _buildRow(title: "Trash", price: 5),
                  _buildRow(title: "Parking", price: 5),
                  _buildRow(title: "Total Amount", price: 5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow({required String title, required double price}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          "\$${price.toStringAsFixed(2)}",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
