import 'dart:io';

void main() {
  List<Product> products = [];
  while (true) {
    stdout.writeln('Xin chào bạn, Vui lòng chọn các chức năng sau: ');
    stdout.writeln('1. Thêm mới san pham');
    stdout.writeln('2. Hiển thị danh sách sp');
    stdout.writeln('3. Tìm sp theo ten');
    stdout.writeln('4. Ban SP');
    stdout.writeln('5. Thoat chuong trinh');
    int option = int.parse(stdin.readLineSync()!);
    if (option == 1) {
      stdout.writeln('Nhập tên SP: ');
      String name = stdin.readLineSync()!;

      stdout.writeln('Nhập gia tien: ');
      double price = double.parse(stdin.readLineSync()!);
      stdout.writeln('Nhập so luong: ');
      double quality = double.parse(stdin.readLineSync()!);

      Product product = Product(name: name, price: price, quality: quality);

      products.add(product);
      stdout.writeln('Đã SP thành công!');
    } else if (option == 2) {
      for (var product in products) {
        stdout.writeln(product.introduce());
      }
    } else if (option == 3) {
      stdout.writeln('Nhập ten sp can tim: ');
      String? name = stdin.readLineSync();
      Product? findProduct;
      for (var product in products) {
        if (name == product.name) {
          findProduct = product;
        }
      }
      if (findProduct != null) {
        print('SP can tim la: ${findProduct.introduce()}');
      }
      
    } 
    else if (option ==4) {
      stdout.writeln('Nhập ten sp can ban: ');
      String? name = stdin.readLineSync();
      Product? findProduct;
      for (var product in products) {
        if (name == product.name && product.quality > 0) {
          findProduct = product;
          product.quality--;
        }
      }
      if (!(findProduct != null && findProduct.quality > 0)) {
       print('San pham khong ton tai hoac het hang');
      }
    }
    else {
      exit(0);
    }
  }
}

class Product {
  String name;
  double price;
  double quality;

  Product({required this.name, required this.price, required this.quality});

  String introduce() {
    return 'SP ten $name, co gia tien la $price, so luong ton kho $quality';
  }
}
