import '../main.dart';

class ProductsService {

  //metho to get all products
  Future <List<Map<String, dynamic>>> getAllProducts () async {
    //wrap the query in a try-catch block
    try {
      final products = await supabase.from('products').select('*,categories(name),shops(name),product_images(url,position)').eq('hidden', false);
      if (products.isNotEmpty) {
        return List<Map<String, dynamic>>.from(products);
      }
      return [];
    } catch (error) {
      print(error);
      return [];
    }
  }

  //method to get products by category
  Future <List<Map<String, dynamic>>> getProductsByCategory (String category) async {
    //wrap the query in a try-catch block
    try {
      final products = await supabase
          .from('products')
          .select('*,categories!inner(name),shops(name),types(name),product_images(url,position)')
          .eq('categories.name', category)
          .eq('hidden', false);
      if (products.isNotEmpty) {
        return List<Map<String, dynamic>>.from(products);
      }
      return [];
    } catch (error) {
      print(error);
      return []; 
    }
  }

  Future<List<Map<String, dynamic>>> typesFor(String category) async {
    try {
      final rows = await supabase
          .from('category_types')
          .select('types(id, name), categories!inner(name)')
          .eq('categories.name', category);
      return [
        for (final row in rows)
          if (row['types'] is Map) Map<String, dynamic>.from(row['types'] as Map),
      ];
    } catch (error) {
      print(error);
      return [];
    }
  }
}