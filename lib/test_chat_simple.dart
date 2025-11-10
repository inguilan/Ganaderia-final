import 'package:flutter/material.dart';

class TestChatBot extends StatefulWidget {
  @override
  _TestChatBotState createState() => _TestChatBotState();
}

class _TestChatBotState extends State<TestChatBot> {
  final TextEditingController _controller = TextEditingController();
  List<String> messages = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test Chat IA'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(messages[index]));
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Escribe tu pregunta...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    String message = _controller.text;
                    if (message.isNotEmpty) {
                      setState(() {
                        messages.add('Tú: $message');
                        messages.add('IA: Respuesta de prueba para "$message"');
                      });
                      _controller.clear();
                    }
                  },
                  child: Text('Enviar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
