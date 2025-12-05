import 'package:flutter/material.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  double _diasRemate = 3;
  double _diasCritico = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de caducidad'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración de umbrales',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Define cuándo un producto debe mostrarse como remate o crítico según su fecha de caducidad.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // ------------------ REMATE ------------------
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.local_offer, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Zona de remate',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Producto se marcará como REMATE cuando falten $_diasRemate día(s) para su caducidad.',
                    ),
                    Slider(
                      min: 1,
                      max: 10,
                      divisions: 9,
                      value: _diasRemate,
                      label: _diasRemate.toInt().toString(),
                      activeColor: Colors.orange,
                      onChanged: (v) {
                        setState(() => _diasRemate = v);
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Chip(
                        label: Text(
                          '${_diasRemate.toInt()} días antes',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ------------------ CRÍTICO ------------------
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.warning_amber_rounded, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Zona crítica',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Producto será CRÍTICO cuando hayan pasado $_diasCritico día(s) desde su caducidad.',
                    ),
                    Slider(
                      min: 0,
                      max: 7,
                      divisions: 7,
                      value: _diasCritico,
                      label: _diasCritico.toInt().toString(),
                      activeColor: Colors.red,
                      onChanged: (v) {
                        setState(() => _diasCritico = v);
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Chip(
                        label: Text(
                          '${_diasCritico.toInt()} días después',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // BOTÓN APLICAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Configuración aplicada correctamente'),
                    ),
                  );
                },
                icon: const Icon(Icons.save),
                label: const Text('Aplicar configuración'),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Cómo se interpreta en CADI:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),

            _leyendaEstado(
              color: Colors.green,
              titulo: 'OK',
              descripcion:
                  'Producto aún dentro de fecha y fuera del rango de remate.',
            ),

            _leyendaEstado(
              color: Colors.orange,
              titulo: 'Remate',
              descripcion:
                  'Producto próximo a caducar según el umbral configurado.',
            ),

            _leyendaEstado(
              color: Colors.red,
              titulo: 'Caducado',
              descripcion:
                  'La fecha de caducidad ya fue superada.',
            ),

            _leyendaEstado(
              color: Colors.red.shade900,
              titulo: 'Crítico',
              descripcion:
                  'Producto caducado desde hace más días de lo permitido.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _leyendaEstado({
    required Color color,
    required String titulo,
    required String descripcion,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(radius: 8, backgroundColor: color),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$titulo: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: descripcion),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}