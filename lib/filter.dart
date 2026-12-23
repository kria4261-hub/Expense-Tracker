import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'main.dart';

class display extends StatefulWidget
{
  final List <Expense> expense ;
  const display({super.key, required this.expense});
  @override
  State<display> createState()=> _StateDisplay();
}

class _StateDisplay extends State<display>
{
  List <Expense> filtered=[] ;
  final start= TextEditingController() ;
  final end= TextEditingController() ;
  DateTimeRange ? selectedRange ;

  @override
  void initState(){
    super.initState();
    filtered= widget.expense;
  }

  Future<void> rangePick () async{
    final range= await showDateRangePicker(
      context: context, 
      firstDate: DateTime(2026), 
      lastDate: DateTime(2100,12,31),
      initialDateRange: selectedRange ,
      );

    if (range == null || !mounted) return;

    final localized= MaterialLocalizations.of(context);

    setState(() {
      selectedRange= range ;
      start.text= localized.formatCompactDate(range.start);
      end.text= localized.formatCompactDate(range.end);
    });
  }

  void applyfilt(){
    final range= selectedRange;
    if (range == null) return ;

    setState(() {
      filtered= widget.expense.where((e){
      final day= DateUtils.dateOnly(e.date);
      return !day.isBefore(range.start) && !day.isAfter(range.end);
    }).toList();
      });
  }

  Widget getDate(String label, TextEditingController controller){
    return Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: true,
                  onTap: rangePick,
                  decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                  hintText: label,
                  suffixIcon: Icon(Icons.calendar_month) ,
                
              ),),
              );
  }

  @override
  void dispose(){
    start.dispose();
    end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Filter'),),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Row(children: [
              getDate('Start Date', start),
              SizedBox(width: 20,),
              getDate('End Date', end),
            ],),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.amber
              ),
              onPressed: applyfilt, 
              child: const Text('Apply')),
            ),
            Expanded(
              child: filtered.isEmpty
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
                    for(int i=0; i<filtered.length; i++ )
                    DataRow(cells: [
                      DataCell(Text('${i+1}')),
                      DataCell(Text(DateFormat('yyyy-MM-dd').format(filtered[i].date))),
                      DataCell(Text(filtered[i].header)),
                      DataCell(Text(
                        filtered[i].dropdownvalue == 'Expense'
                          ? '-${filtered[i].amount}'
                          : '+${filtered[i].amount}',
                        style: TextStyle(
                          color: filtered[i].dropdownvalue == 'Expense'? Colors.red : Colors.green ,
                        ),
                        
                        )),
                      
                      
                  ])
                  ]),
            ),),)
          ],
        ),
      )
    );
  }
}