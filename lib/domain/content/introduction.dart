import '../msg.dart';

/// Parts of the app that arrive one after the other, so the first days stay simple.
class Introduction {
  const Introduction(this.key, this.day, this.title, this.body, this.action, this.path, {this.intents = const {}});
  final String key, path;

  /// Day of use on which it appears. The first day is 1.
  final int day;
  final Msg title, body, action;

  /// Appears on the first day for people who asked for this.
  final Set<String> intents;

  bool open({required int dayNumber, required bool everything, required Iterable<String> chosen}) =>
      everything || dayNumber >= day || chosen.any(intents.contains);
}

const introductions = <Introduction>[
  Introduction(
    'mission',
    2,
    Msg('Meet Mission Control'),
    Msg('Open your whole workspace on a laptop, straight from this iPhone. No account, no internet.'),
    Msg('Take the tour'),
    '/mission-tour',
  ),
  Introduction(
    'screentime',
    3,
    Msg('Win time back from your phone'),
    Msg('Watch a normal week first, then lower the budget in small steps.'),
    Msg('Have a look'),
    '/screentime',
    intents: {'phone'},
  ),
  Introduction(
    'sport',
    4,
    Msg('Movement counts here too'),
    Msg('Log a workout in two taps, or import it from Apple Health. The Gym Bay grows with it.'),
    Msg('Open Sport'),
    '/sport',
    intents: {'sport'},
  ),
  Introduction(
    'books',
    5,
    Msg('A quiet library'),
    Msg('Add the book on your bedside table and see when you will finish it.'),
    Msg('Open Reading'),
    '/books',
    intents: {'reading', 'study'},
  ),
  Introduction(
    'work',
    6,
    Msg('Work that ends on time'),
    Msg('Clock in, see your hours, and close the day with a short shutdown.'),
    Msg('Open Work'),
    '/work',
    intents: {'work'},
  ),
  Introduction(
    'review',
    7,
    Msg('Your first week'),
    Msg('Five minutes to look back: wins, misses, and one thing to change.'),
    Msg('Review the week'),
    '/review',
  ),
  Introduction(
    'shop',
    9,
    Msg('Your coins want to be spent'),
    Msg('Decorate the station, dress Juno, or set a price on a treat of your own.'),
    Msg('Open the shop'),
    '/shop',
  ),
  Introduction(
    'insights',
    10,
    Msg('Your days start to tell something'),
    Msg('After 14 days Apogee compares them, with the number of days behind every sentence.'),
    Msg('See insights'),
    '/insights',
  ),
];
