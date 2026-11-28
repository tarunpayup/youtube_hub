import 'package:dio/dio.dart';

class ApiException implements Exception{
  const ApiException({this.message, this.statusCode});

  final String? message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e){
    switch(e.type){
      case DioExceptionType.connectionTimeout:
        return const ApiException(message: "The connection request time out. Please try again.", statusCode: 1101);

      case DioExceptionType.sendTimeout:
        return const ApiException(message: "The send request time out. Please try again.", statusCode: 1102);  

      case DioExceptionType.receiveTimeout:
        return const ApiException(message: "The packet recieving request time out. Please try again.", statusCode: 1103);      
      
      case DioExceptionType.connectionError:
        return const ApiException(message: "The system connection responds error in runtime", statusCode: 2101);

      case DioExceptionType.badResponse:
        return const ApiException(message: "No specific result found", statusCode: 2102);

      case DioExceptionType.cancel:
        return const ApiException(message: "The specific result or response cancels", statusCode: 2103);      

      default:
        return const ApiException(message: "Something went wrong", statusCode: 500);      
    }
  }

  @override
  String toString() => message ?? 'Something went wrong';
}