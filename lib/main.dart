import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
void main(){
  runApp(const MyApp());
}

class MyApp extends StatelessWidget{
  const MyApp({super.key});
  @override

  Widget build(BuildContext context){
    return const MaterialApp(
    debugShowCheckedModeBanner: false, //Solo quita el banner rojo 
    home: GuessNumberScreen(),
  );
  }
}

class GuessNumberScreen extends StatefulWidget{
  const GuessNumberScreen({super.key});
  @override
  State<GuessNumberScreen> createState() => _GuessNumberScreenState ();
  }

  class _GuessNumberScreenState  extends State<GuessNumberScreen>{
    
    String getdificultadText(){//esto es para el texto del slider
      switch(dificultad){
        case 0:
        return "Facil";
        case 1:
        return "Medio";
        case 2:
        return "Dificil";
        case 3:
        return "Extremo";
        default:
        return "";

      }

    }


    final TextEditingController _controller = TextEditingController();
    //Definir variables que vamos a ocupar
    int dificultad = 0;
    int randomNumber = 0;
    int intentosRest  = 0;
    int rangoMaximo = 10;

    List <int> listaMayores = [];
    List <int> listaMenores = [];

    List<Map<String,dynamic>> gameHistory = [];
    
    //iniciamos el juego
    @override
    void initState(){
      super.initState();
      startGame();
    }

    void startGame(){ 

      //grado de dificultaf
    switch (dificultad){
      case 0:
      rangoMaximo = 10;
      intentosRest  = 5;
      break;  
      case 1:
      rangoMaximo = 20;
      intentosRest  = 8;
      break;  
      case 2:
      rangoMaximo = 100;
      intentosRest  = 15;
      break;  
      case 3:
      rangoMaximo = 1000;
      intentosRest  = 25;
      break;  

    }
    randomNumber = Random().nextInt(rangoMaximo) + 1;

    listaMayores.clear();
    listaMenores.clear();
    _controller.clear();
  }

  void checkNumber(){
    if(_controller.text.isEmpty) return; 
    int? value = int.tryParse(_controller.text);

    if(value == null){
    showError("Ingrese solo Numeros");
    return;
  }

  //Validamos el rango
  if (value < 1 || value > rangoMaximo) {
  showError("El número debe estar entre 1 y $rangoMaximo");
  return;
  }

  setState(() {
    intentosRest--; //Restamos los intentos
    if(value < randomNumber){ //si se cumple lo agregamos a Mayor que
    listaMayores.add(value);
    }
    else if (value > randomNumber){//si se cumple lo agregamos a Menor que
      listaMenores.add(value);
    }
    else{
      endGame(true);
      return;
    }

    if(intentosRest == 0){//si los intentos llegan a cero termina  
      endGame(false);
    }

     });
    _controller.clear();//limpiamos el input 
  } 

  

  void endGame(bool won){
      gameHistory.add({
        "number": randomNumber,
        "won": won,
      });
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(won ? "Ganaste" : "Perdiste"),
          content: Text("El numero era: $randomNumber"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  startGame(); //Se reinicia el juego
                });
              },
              child: const Text("Reiniciar"),
            ),
          ],
        ),
      );
    }

  void showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }


  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("Adivina el Numero"),
      ),
      
      body:Column(
        children:[
          const SizedBox(height: 15),

          Row(
            children:[
               //------Ingresar Intentos--------
               Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Ingresa tu número",
                    hintText: "####",
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    ),
                  ),
               ),

               const SizedBox(width: 15),
               Column(
                children:[
                  const Text(
                    "Intentos",
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    intentosRest.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                     ),
                  ),
                ],
               ),

            ],
          ),
          //------BOTON Adivinar--------
          ElevatedButton(
            onPressed: checkNumber,
            child: const Text("Adivinar"),
            ),

          
            //------Columnas Mayor que, Menor que e Historial--------
            Expanded(
              child: Row(
                children: [
                  buildColumn("Mayor que", listaMayores), //Columna mayor que
                  buildColumn("Menor que", listaMenores),  //Columna menor que
                  buildHistoryColumn(), // Columna historial
                ],
              ),
            ),

            //------Texto DIFICULTAD--------
          const SizedBox(height:10),

          Text(
            getdificultadText(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          //------SLIDER Dificultad--------
          Slider(
            value: dificultad.toDouble(),
            min: 0,
            max: 3,
            divisions: 3, 
            label: dificultad.toString(),
            onChanged:(double value){
              setState((){
                dificultad = value.toInt(); //Conertimos a int 
                startGame(); //Aqui lo reiniciamos
              });
            },
          ),
        ],
      ),
    );
 }    


    Widget buildColumn(String title, List<int> list) {
  return Expanded(
    child: Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
      ),
      child: Column(
        children: [
          Text(title),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                return Text(list[index].toString());
              },
            ),
          ),
        ],
      ),
    ),
  );
}

    Widget buildHistoryColumn(){
      return Expanded(
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
          ),
          child: Column(
            children: [
              const Text(
                "Historial",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8,),
              Expanded(
                child: ListView.builder(
                  itemCount: gameHistory.length,
                  itemBuilder: (context, index){
                    final item = gameHistory[index];

                    return Text(
                      item["number"].toString(),
                      style: TextStyle(
                        //aqui preguntamos si ganamos, si ganamos es verde y si perdemos rojo
                        color: item["won"] ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );

    }

  }

  