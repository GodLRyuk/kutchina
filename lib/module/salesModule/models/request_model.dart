// This is a dumy model for texting purpose


enum RequestType {credit, expense, leave }

class RequestModel {
  final String id;
  final String title;
  final String subTitle;
  final String raisedBy;
  final num? amount;
  final num? requestedAmount;
  final RequestType type;


  const RequestModel({
    required this.id,
    required this.title,
    required this.subTitle,
    required this.raisedBy,
    this.amount,
    this.requestedAmount,
    required this.type

  });



}