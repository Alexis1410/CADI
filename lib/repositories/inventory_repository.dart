import '../models/product.dart';
import '../models/expiry_settings.dart'; // Config de umbrales

class InventoryRepository {
  InventoryRepository._internal();
  static final InventoryRepository _instance = InventoryRepository._internal();
  factory InventoryRepository() => _instance;

  final List<Product> _products = [
    Product(
      codigo: '7501000123456',
      nombre: 'Leche entera 1L',
      categoria: 'Lácteos',
      stock: 24,
      caducidad: DateTime.now().add(const Duration(days: 5)),
    ),
    Product(
      codigo: '7502000654321',
      nombre: 'Yoghurt fresa 1L',
      categoria: 'Lácteos',
      stock: 12,
      caducidad: DateTime.now().add(const Duration(days: 1)),
    ),
    Product(
      codigo: '9876543210000',
      nombre: 'Jamón 500g',
      categoria: 'Embutidos',
      stock: 5,
      caducidad: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<Product> get products => _products;

  void upsert(Product p) {
    final idx = _products.indexWhere((e) => e.codigo == p.codigo);
    if (idx == -1) {
      _products.add(p);
    } else {
      _products[idx] = p;
    }
  }

  void remove(Product p) {
    _products.removeWhere((e) => e.codigo == p.codigo);
  }

  /// Buscar producto por código (la usa el escáner).
  Product? findByCodigo(String codigo) {
    try {
      return _products.firstWhere((p) => p.codigo == codigo);
    } catch (_) {
      return null;
    }
  }

  // ======= GETTERS BASADOS EN UMBRALES =======

  /// Productos que vencen en [remateDaysBefore] días o menos (>=0).
  List<Product> get paraRemate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day); // sin horas
    final settings = ExpirySettings();

    return _products.where((p) {
      final diff = p.caducidad.difference(today).inDays;
      return diff >= 0 && diff <= settings.remateDaysBefore;
    }).toList();
  }

  /// Productos caducados (fecha ya pasó, sin distinguir críticos).
  List<Product> get caducados {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _products.where((p) => p.caducidad.isBefore(today)).toList();
  }

  /// Productos "críticos": llevan MÁS de [criticoDaysAfter] días caducados.
  List<Product> get criticos {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final settings = ExpirySettings();

    return _products.where((p) {
      if (!p.caducidad.isBefore(today)) return false;
      final diasPasados = today.difference(p.caducidad).inDays;
      return diasPasados > settings.criticoDaysAfter;
    }).toList();
  }

  /// Productos OK: ni remate ni caducados.
  List<Product> get ok {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final settings = ExpirySettings();

    return _products.where((p) {
      final diff = p.caducidad.difference(today).inDays;
      final esFuturo = diff >= 0;

      final esRemate = esFuturo && diff <= settings.remateDaysBefore;
      final esCaducado = p.caducidad.isBefore(today);

      return !esRemate && !esCaducado;
    }).toList();
  }

  // ======= HELPERS DE PRIORIDAD (para el inventario) =======

  /// Caducados que NO son críticos (para poder separarlos visualmente).
  List<Product> get caducadosNoCriticos {
    final idsCriticos = criticos.map((p) => p.codigo).toSet();
    return caducados.where((p) => !idsCriticos.contains(p.codigo)).toList();
  }

  /// Lista de alta prioridad: primero críticos, luego caducados no críticos.
  ///
  /// Útil para la sección "Críticos y caducados" del inventario.
  List<Product> get prioritarios {
    return [
      ...criticos,
      ...caducadosNoCriticos,
    ];
  }

  /// Todos los productos ordenados por prioridad:
  /// 1) Críticos
  /// 2) Caducados no críticos
  /// 3) Para remate
  /// 4) OK
  List<Product> get ordenadosPorPrioridad {
    final idsYaAgregados = <String>{};
    final resultado = <Product>[];

    void agregarLista(List<Product> lista) {
      for (final p in lista) {
        if (!idsYaAgregados.contains(p.codigo)) {
          idsYaAgregados.add(p.codigo);
          resultado.add(p);
        }
      }
    }

    agregarLista(criticos);
    agregarLista(caducadosNoCriticos);
    agregarLista(paraRemate);
    agregarLista(ok);

    return resultado;
  }
}