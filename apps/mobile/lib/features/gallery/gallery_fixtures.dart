/// Fictional sample content for the design gallery and tests.
/// It is never sent to the server or shown to real users.
abstract final class GalleryFixtures {
  static const name = 'Aanya Kulkarni';
  static const longName =
      'Aanya Venkatanarasimharajuvaripeta Kulkarni-Deshmukh';

  static final entries = [
    (
      date: DateTime(2026, 5, 25),
      title: 'Completed my placement interview today.',
      category: 'Achievement',
      bookmarked: true,
    ),
    (
      date: DateTime(2026, 5, 24),
      title: 'Went for a long walk by the river and felt refreshed.',
      category: 'Personal',
      bookmarked: false,
    ),
    (
      date: DateTime(2026, 5, 23),
      title:
          'Learned about system design. The chapter on caching finally made '
          'sense after I drew it out, and I explained it to Rohan over tea '
          'without looking at my notes once.',
      category: 'Learning',
      bookmarked: false,
    ),
  ];
}
