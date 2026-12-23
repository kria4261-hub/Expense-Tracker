import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'main.dart';
import 'filter.dart';

class data extends StatefulWidget
{
  final List<Expense> expense;
  final void Function (int index) onDelete;
  final void Function (int index) show;
  const data({super.key, required this.expense, required this.onDelete,  required this.show});
  @override
  State<data> createState ()=> _dataState();
}

class _dataState extends State<data>
{
  @override
  Widget build(BuildContext context)
  {
    final list= widget.expense ;
    return Padding(
          padding: EdgeInsets.all(20),
          child: Column(
          children: [
            Row(
              children: [
                Text('Recent',style: TextStyle(fontSize: 18),),
                SizedBox(width: 200,),
                
                IconButton(
                  onPressed:(){
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context)=> display(expense: list)),
                      );
                  },
                  icon: Icon(Icons.tune,), ),
              ],
            ),
            Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('S.N')),
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Heading')),
                    DataColumn(label: Text('Amount')),
                    DataColumn(label: Text('Actions'))
                  ], 
                  rows: [
                    for(int i=0; i<list.length; i++ )
                    DataRow(cells: [
                      DataCell(Text('${i+1}')),
                      DataCell(Text(DateFormat('yyyy-MM-dd').format(list[i].date))),
                      DataCell(Text(list[i].header)),
                      DataCell(Text(
                        list[i].dropdownvalue == 'Expense'
                          ? '-${list[i].amount}'
                          : '+${list[i].amount}',
                        style: TextStyle(
                          color: list[i].dropdownvalue == 'Expense'? Colors.red : Colors.green ,
                        ),
                        
                        )),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              onPressed: (){
                                widget.show(i);
                              },
                              icon: Icon(Icons.edit),
                              ),
                            IconButton(
                              onPressed:(){
                                widget.onDelete(i);
                                setState(() {});
                              },
                              icon: Icon(Icons.delete),
                              ),
                            ],
                        )

                      ),
                      
                  ])
                  ]),
          ),),),
          ],
        ),);
  }
}