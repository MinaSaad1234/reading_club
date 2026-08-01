class ChapterData {
  final int number;
  final String title;
  final String description;
  final List<String> topics;

  const ChapterData({
    required this.number,
    required this.title,
    required this.description,
    required this.topics,
  });
}

const List<ChapterData> headFirstJavaChapters = [
  ChapterData(
    number: 1,
    title: 'Breaking the Surface',
    description: 'Dive in: A Quick Dip. Learn how Java works, the anatomy of a class, the main() method, looping, and conditional branching.',
    topics: ['The way Java works', 'Code structure in Java', 'Anatomy of a class', 'The main() method', 'Looping', 'Conditional branching'],
  ),
  ChapterData(
    number: 2,
    title: 'A Trip to Objectville',
    description: 'Classes and Objects. Understand Object-Oriented Programming, classes, objects, and how to make your first object.',
    topics: ['Object-Oriented Programming', 'Classes and Objects', 'Inheritance basics', 'Overriding methods', 'Making your first object', 'The Garbage Collector'],
  ),
  ChapterData(
    number: 3,
    title: 'Know Your Variables',
    description: 'Primitives and References. Learn how to declare variables, understand primitive types, reference variables, and arrays.',
    topics: ['Declaring a variable', 'Primitive types', 'Reference variables', 'Object declaration and assignment', 'Arrays'],
  ),
  ChapterData(
    number: 4,
    title: 'How Objects Behave',
    description: 'Methods and Instance Variables. Dive deep into state and behavior — how instance variables hold an object\'s state and how methods operate on that state.',
    topics: ['Methods', 'Method parameters', 'Return types', 'Pass-by-value', 'Getters and Setters', 'Encapsulation', 'Instance variables'],
  ),
  ChapterData(
    number: 5,
    title: 'Extra-Strength Methods',
    description: 'Writing a Program. Build a real game, use the enhanced for loop, and learn how to cast primitives and convert strings to integers.',
    topics: ['Building a Real Game', 'The enhanced for loop', 'Casting primitives', 'Converting Strings to ints'],
  ),
  ChapterData(
    number: 6,
    title: 'Using the Java Library',
    description: 'The Java API. Get familiar with the ArrayList class, the Java API, packages, and using library classes in your projects.',
    topics: ['ArrayList', 'Java API', 'Packages', 'Using library classes'],
  ),
  ChapterData(
    number: 7,
    title: 'Better Living in Objectville',
    description: 'Inheritance and Polymorphism. Learn about inheritance, polymorphism, method overriding, and the IS-A vs HAS-A relationships.',
    topics: ['Inheritance', 'Polymorphism', 'Overriding', 'IS-A and HAS-A relationships'],
  ),
  ChapterData(
    number: 8,
    title: 'Serious Polymorphism',
    description: 'Interfaces and Abstract Classes. Discover abstract classes, interfaces, polymorphism in depth, and the methods of the Object class.',
    topics: ['Interfaces', 'Abstract classes', 'Polymorphism in depth', 'Object class methods'],
  ),
  ChapterData(
    number: 9,
    title: 'Life and Death of an Object',
    description: 'Constructors and Garbage Collection. Learn about constructors, variable scope, the stack and heap, and how the garbage collector frees memory.',
    topics: ['Constructors', 'Superclass constructors', 'Variable scope', 'The Stack and the Heap', 'Garbage collection'],
  ),
  ChapterData(
    number: 10,
    title: 'Numbers Matter',
    description: 'Numbers and Statics. Understand the Math class, static methods and variables, final variables, and wrapper classes with autoboxing.',
    topics: ['Math class', 'Static methods and variables', 'Final variables', 'Wrapper classes', 'Autoboxing', 'Number formatting'],
  ),
  ChapterData(
    number: 11,
    title: 'Data Structures',
    description: 'Collections and Generics. Work with the Collections framework, Generics, Sorting algorithms, and using Set and Map.',
    topics: ['Collections', 'Generics', 'Sorting', 'Comparable and Comparator', 'Set and Map'],
  ),
  ChapterData(
    number: 12,
    title: 'Lambdas and Streams',
    description: 'Functional Programming. Write cleaner code using Lambdas, Functional interfaces, Method references, and the Streams API.',
    topics: ['Lambdas', 'Functional interfaces', 'Method references', 'Streams API'],
  ),
  ChapterData(
    number: 13,
    title: 'Risky Behavior',
    description: 'Exception Handling. Learn to handle exceptions gracefully using Try/Catch and Finally blocks, and understand checked vs unchecked exceptions.',
    topics: ['Exceptions', 'Try/Catch blocks', 'Finally block', 'Checked and Unchecked exceptions'],
  ),
  ChapterData(
    number: 14,
    title: 'The Swing Connection',
    description: 'GUI Setup. Create Graphical User Interfaces using JFrame, understand event handling, inner classes, and event listeners.',
    topics: ['GUI creation', 'JFrame', 'Event handling', 'Inner classes', 'Listeners'],
  ),
  ChapterData(
    number: 15,
    title: 'Working with Packages',
    description: 'Deployment. Package your code into Jar files, organize it in packages, and learn about deployment and manifest files.',
    topics: ['Jar files', 'Packages', 'Deployment', 'Manifest files'],
  ),
  ChapterData(
    number: 16,
    title: 'Data Structures in Depth',
    description: 'Advanced Collections. Take a deeper dive into data structures like TreeSet, HashMap, linked structures, and the concepts of hashing.',
    topics: ['TreeSet', 'HashMap', 'Linked structures', 'Hashing'],
  ),
  ChapterData(
    number: 17,
    title: 'Distributed Computing',
    description: 'RMI and Networking. Build networked applications using RMI, understand client-server architecture, Sockets, and multithreading basics.',
    topics: ['RMI', 'Client-server architecture', 'Sockets', 'Multithreading basics'],
  ),
  ChapterData(
    number: 18,
    title: 'Finish Line',
    description: 'Final Review. Wrap up the journey with a final review, a preview of advanced topics, and next steps for learning Java.',
    topics: ['Final review', 'Advanced topics preview', 'Next steps'],
  ),
];
