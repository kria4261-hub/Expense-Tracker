import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'bar.dart';
import 'recent.dart';
import 'search.dart';

void main(){
  runApp(app());
}

class app extends StatelessWidget
{
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Home(),
    );
  }
}

class Home extends StatefulWidget
{
  @override
  State <Home> createState()=> _HomeState();
}

class Expense{
    final String dropdownvalue;
    final String header;
    final double amount;
    final DateTime date;
    Expense(this.header, this.amount, this.dropdownvalue, {DateTime ? date}): date=date ?? DateTime.now();

    Map<String, dynamic> toJson() => {
        'header': header,
        'amount': amount,
        'type': dropdownvalue,
        'date': date.toIso8601String(),
      };

  // unpacking: Map -> Expense
  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        json['header'],
        json['amount'],
        json['type'],
        date: DateTime.parse(json['date']),
      );
}

class _HomeState extends State<Home>
{
  List<Expense> _expense=[];
  double get total => _expense.fold(0.0, (sum, e) => sum + e.amount);
  final _textcontroller1= TextEditingController();
  final _textcontroller2= TextEditingController();

  @override
  void initState(){
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs= await SharedPreferences.getInstance();
    final saved=prefs.getStringList('expense')??[] ;
    setState(() {
      _expense = saved.map((s) => Expense.fromJson(jsonDecode(s))).toList();
    });
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final str=  _expense.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('expense', str);
  }

  Future<void> removeItem(int index) async{
    setState(() => _expense.removeAt(index));
    await _saveItems();
  }

  void submit(){
    final header= _textcontroller1.text;
    final amount= double.tryParse(_textcontroller2.text);

    if (header.isEmpty || amount == null) return; 

    setState(() {
      if(_editIdx==null){
      _expense.add(Expense(header, amount, dropdownvalue));
      }
      else{
        _expense[_editIdx!]= Expense(header, amount, dropdownvalue, date: _expense[_editIdx!].date);
      }
    });
    _saveItems();
    _textcontroller1.clear();
    _textcontroller2.clear();
    Navigator.pop(context);
  }

  String dropdownvalue = 'Expense' ;
  var items=[
    'Expense',
    'Savings',
  ];

  int? _editIdx;
  void showFrm(BuildContext context, {int ? index})
  {
    _editIdx= index;
    final old= index==null ? null : _expense[index];
    _textcontroller1.text= old==null ? '':old.header ;
    _textcontroller2.text= old==null ? '':old.amount.toString() ;
    dropdownvalue= old?.dropdownvalue?? 'Expense';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx)=> Padding(
        padding: EdgeInsets.fromLTRB(
        50,
        50,
        50,
        50 + MediaQuery.of(ctx).viewInsets.bottom,
      ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              child: Center(
                child: Column(
                  children: [
                    TextField(
                      controller: _textcontroller1,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Header'
                      ),
                      onSubmitted: (_)=>submit(),
                    ),
                    SizedBox(height: 20,),
                    TextField(
                      controller: _textcontroller2,
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        border: OutlineInputBorder()
                      ),
                      onSubmitted: (_)=>submit(),
                    ),
                    StatefulBuilder(
                      builder: (context, setDdm){
                        return DropdownButton(
                          value: dropdownvalue,
                          items: items.map((String i){
                            return DropdownMenuItem(value: i, child: Text(i));
                          }).toList(),
                          onChanged: (String ? newvval){
                            setDdm(() {
                              dropdownvalue= newvval!;
                            });
                          },
                        );
                      }),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: submit, 
                          child: Text('Submit')
                      ),
                      ElevatedButton(
                        onPressed: ()=> Navigator.pop(context), 
                        child: Text('Close')
                      ),
                      ],
                    ),
                    
                  ],
                ),
              ),
            ),
          ],
        ),
      )
      );
  }

  @override
  void dispose()
  {
    _textcontroller1.dispose();
    _textcontroller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        appBar: AppBar(
          title: Text('Hello Krisha,'),
          backgroundColor: Colors.blueGrey,
          toolbarHeight: 80,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: CircleAvatar(
            radius: 10,
          ),

          actions: [

            IconButton(
              onPressed: (){
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context)=> dispSearch(expense: _expense,)));
              },
              icon: Icon(Icons.search)
              ),

            IconButton(
              onPressed: (){}, 
              icon: Icon(Icons.notifications)
              ),
          ],
        ),
        
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: Builder(
          builder: (context)=> FloatingActionButton(
            onPressed: ()=> showFrm(context),
            tooltip:'Add',
            child: Icon(Icons.add),
        ),
        ),

        body: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            children: [
              Text('Balance',
              textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                textAlign: TextAlign.left,
                '${total.toString()}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              graph(expense: _expense,),
              Expanded(
                child: data(expense: _expense, onDelete: removeItem, show: (i)=>showFrm(context, index: i),),
              ),
            ],
          ),
        ),
      );
  }
}