import 'models/book.dart';

/// Hardcoded book list (no admin panel needed).
List<Book> sampleBooks() => [
      Book(
        id: '1',
        title: 'Noli Me Tangere',
        author: 'Jose Rizal',
        genre: 'Classic',
        description:
            'A novel exposing the abuses of the Spanish colonial government and clergy in the Philippines.',
      ),
      Book(
        id: '2',
        title: 'El Filibusterismo',
        author: 'Jose Rizal',
        genre: 'Classic',
        description:
            'The sequel to Noli Me Tangere, following Simoun\'s plan for revenge and revolution.',
      ),
      Book(
        id: '3',
        title: 'Harry Potter and the Sorcerer\'s Stone',
        author: 'J.K. Rowling',
        genre: 'Fantasy',
        description:
            'A young boy discovers he is a wizard and begins his first year at Hogwarts.',
      ),
      Book(
        id: '4',
        title: 'The Hobbit',
        author: 'J.R.R. Tolkien',
        genre: 'Fantasy',
        description:
            'Bilbo Baggins joins a company of dwarves on a quest to reclaim their mountain home.',
      ),
      Book(
        id: '5',
        title: 'To Kill a Mockingbird',
        author: 'Harper Lee',
        genre: 'Fiction',
        description:
            'A young girl witnesses her father defend a Black man falsely accused in the American South.',
      ),
      Book(
        id: '6',
        title: '1984',
        author: 'George Orwell',
        genre: 'Dystopian',
        description:
            'A man struggles against a totalitarian regime that controls truth and thought.',
      ),
      Book(
        id: '7',
        title: 'The Little Prince',
        author: 'Antoine de Saint-Exupery',
        genre: 'Fable',
        description:
            'A pilot stranded in the desert meets a young prince who traveled from another planet.',
      ),
      Book(
        id: '8',
        title: 'Clean Code',
        author: 'Robert C. Martin',
        genre: 'Programming',
        description:
            'A handbook of practices for writing readable, maintainable code.',
      ),
      Book(
        id: '9',
        title: 'Introduction to Algorithms',
        author: 'Thomas H. Cormen',
        genre: 'Programming',
        description:
            'A comprehensive textbook covering a broad range of algorithms in depth.',
      ),
      Book(
        id: '10',
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        genre: 'Fiction',
        description:
            'A shepherd boy travels in search of treasure and learns to follow his dreams.',
      ),
    ];