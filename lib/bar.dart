import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'main.dart';


class graph extends StatelessWidget
{
  final List<Expense> expense;
  const graph({super.key, required this.expense});

  static const labels= ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  List <double> _getTot(String type){
    List <double> total= [0,0,0,0,0,0,0];
    for(int i=0; i<expense.length; i++)
    {
      int day= expense[i].date.weekday%7;
      if(expense[i].dropdownvalue== type){
        total[day]= total[day]+ expense[i].amount;
      }  
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final exp= _getTot('Expense');
    final save= _getTot('Savings');
    return Column(
        children: [
          SizedBox(
          height: 300,
          child: BarChart(
          BarChartData(
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta)=>Text(labels[value.toInt()])
                )
              )
            ),
            barGroups: List.generate(labels.length, (i){
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(toY: exp[i], color: Colors.amber),
                  BarChartRodData(toY: save[i], color: Colors.blue)
                ]
              );
            }
            )
          ),
        ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.square, color: Colors.amber, size: 12,),
            Text('Expense'),
            SizedBox(width: 40,),
            Icon(Icons.square, color: Colors.blue, size: 12,),
            Text('Savings'),
          ],
        ),
        ],
    );
  }
}