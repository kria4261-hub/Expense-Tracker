import 'package:flutter/material.dart';
import 'package:expensetracker/main.dart';
import 'package:intl/intl.dart';

class dispSearch extends StatefulWidget
{
  final List <Expense> expense;
  const dispSearch({super.key, required this.expense}) ;

  @override
  State<dispSearch> createState()=> _SearchState();
}


class _SearchState extends State<dispSearch>
{
  String res='' ;

  @override
  Widget build(BuildContext context){

    final match= widget.expense.where((item)=>item.header.toLowerCase().contains(res.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Search'),),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            hintText: 'Type here',
            ),
            onChanged: (value)=>setState(()=>res  = value),
          ),

          Expanded(
              child: match.isEmpty
                ?Text('No result')
              : SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection:Axis.horizontal,
                  child: DataTable(
                  columns: const [
                    DataColumn(label: Text('S.N')),
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Heading')),
                    DataColumn(label: Text('Amount')),
                  ], 
                  rows: [
                    for(int i=0; i<match.length; i++ )
                    DataRow(cells: [
                      DataCell(Text('${i+1}')),
                      DataCell(Text(DateFormat('yyyy-MM-dd').format(match[i].date))),
                      DataCell(Text(match[i].header)),
                      DataCell(Text(
                        match[i].dropdownvalue == 'Expense'
                          ? '-${match[i].amount}'
                          : '+${match[i].amount}',
                        style: TextStyle(
                          color: match[i].dropdownvalue == 'Expense'? Colors.red : Colors.green ,
                        ),
                        
                        )),
                      
                      
                  ])
                  ]),
            ),),)
        ],
      ),
        ),
    );
  }
}