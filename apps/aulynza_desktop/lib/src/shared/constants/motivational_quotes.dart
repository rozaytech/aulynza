import 'dart:math';

class MotivationalQuotes {
  static const List<String> quotesPt = [
    "A educação é a arma mais poderosa que você pode usar para mudar o mundo.",
    "O sucesso é a soma de pequenos esforços repetidos dia após dia.",
    "A verdadeira educação consiste em pôr a descoberto o melhor de cada um.",
    "Educar a mente sem educar o coração não é educação.",
    "O futuro pertence àqueles que acreditam na beleza de seus sonhos.",
    "Aprender é a única coisa de que a mente nunca se cansa, nunca tem medo e nunca se arrepende.",
    "A educação é o passaporte para o futuro, pois o amanhã pertence a quem se prepara hoje.",
    "Ensinar não é transferir conhecimento, mas criar as possibilidades para a sua produção ou a sua construção.",
    "O investimento em conhecimento paga sempre os melhores juros.",
    "A mente que se abre a uma nova ideia jamais voltará ao seu tamanho original.",
    "Não há saber mais ou saber menos: há saberes diferentes.",
    "A educação transforma vidas e constrói nações.",
    "O único lugar onde o sucesso vem antes do trabalho é no dicionário.",
    "Aprender nunca esgota a mente.",
    "O conhecimento é a única riqueza que ninguém nos pode tirar."
  ];

  static const List<String> quotesEn = [
    "Education is the most powerful weapon which you can use to change the world.",
    "Success is the sum of small efforts repeated day in and day out.",
    "True education consists in revealing the best in everyone.",
    "Educating the mind without educating the heart is no education at all.",
    "The future belongs to those who believe in the beauty of their dreams.",
    "Learning is the only thing the mind never exhausts, never fears, and never regrets.",
    "Education is the passport to the future, for tomorrow belongs to those who prepare today.",
    "Teaching is not transferring knowledge, but creating the possibilities for its production or construction.",
    "An investment in knowledge pays the best interest.",
    "The mind is not a vessel to be filled, but a fire to be kindled.",
    "Education transforms lives and builds nations.",
    "The only place where success comes before work is in the dictionary.",
    "Learning never exhausts the mind.",
    "Knowledge is the only wealth that no one can take away from us.",
    "The beautiful thing about learning is that no one can take it away from you."
  ];

  static String getRandom({bool isEnglish = false}) {
    final list = isEnglish ? quotesEn : quotesPt;
    return list[Random().nextInt(list.length)];
  }
}