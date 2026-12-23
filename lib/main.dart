import 'package:flutter/material.dart';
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
    Expense(this.header, this.amount, this.dropdownvalue): date=DateTime.now();
}

class _HomeState extends State<Home>
{

  final List<Expense> _expense=[];
  final _textcontroller1= TextEditingController();
  final _textcontroller2= TextEditingController();

  void _submit(){
    final header= _textcontroller1.text;
    final amount= double.tryParse(_textcontroller2.text);

    if (header.isEmpty || amount == null) return; 

    setState(() {
      _expense.add(Expense(header, amount, dropdownvalue));
    });
    _textcontroller1.clear();
    _textcontroller2.clear();
    Navigator.pop(context);
  }

  String dropdownvalue = 'Expense' ;
  var items=[
    'Expense',
    'Savings',
  ];

  void _showFrm(BuildContext context)
  {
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
                      onSubmitted: (_)=>_submit(),
                    ),
                    SizedBox(height: 20,),
                    TextField(
                      controller: _textcontroller2,
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        border: OutlineInputBorder()
                      ),
                      onSubmitted: (_)=>_submit(),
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
                          onPressed: _submit, 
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
            onPressed: ()=> _showFrm(context),
            tooltip:'Add',
            child: Icon(Icons.add),
        ),
        ),

        body: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            children: [
              graph(expense: _expense,),
              Expanded(
                child: data(expense: _expense),
              ),
            ],
          ),
        ),
      );
  }
}