void main() {
  Cat doraemon = Cat('Doraemon', '5 years', 'Blue');
  print(doraemon.getInfo());
}

class Animal {
  String name;
  String age;

  Animal(this.name, this.age);

  getInfo() {
    return 'Name: $name, Age: $age';
  }
}


// XIn chao
class Cat extends Animal {
  String color;

  Cat(String name, String age, this.color) : super(name, age);

  @override
  getInfo() {
  
    return '${super.getInfo()}, Color: $color';
  }
}
