import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../error/failures.dart';

/// Data katmanındaki istisnaları domain'in anlayacağı [Failure]'a çevirir.
Future<Either<Failure, T>> guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on Failure catch (f) {
    return Left(f);
  } on FirebaseAuthException catch (e) {
    return Left(Failure(_authCode(e.code), e.message));
  } on FirebaseFunctionsException catch (e) {
    final code = (e.code == 'unavailable' || e.code == 'deadline-exceeded')
        ? FailureCode.network
        : FailureCode.unknown;
    return Left(Failure(code, e.message));
  } on FirebaseException catch (e) {
    switch (e.code) {
      case 'permission-denied':
        return Left(Failure(FailureCode.permission, e.message));
      case 'unavailable':
      case 'deadline-exceeded':
        return Left(Failure(FailureCode.network, e.message));
      case 'not-found':
        return Left(Failure(FailureCode.notFound, e.message));
      default:
        return Left(Failure(FailureCode.unknown, e.message));
    }
  } catch (e) {
    return Left(Failure(FailureCode.unknown, '$e'));
  }
}

FailureCode _authCode(String code) {
  switch (code) {
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-email':
    case 'invalid-login-credentials':
      return FailureCode.credentials;
    case 'email-already-in-use':
      return FailureCode.emailInUse;
    case 'weak-password':
      return FailureCode.weakPassword;
    case 'network-request-failed':
      return FailureCode.network;
    case 'too-many-requests':
      return FailureCode.tooManyRequests;
    case 'user-disabled':
      return FailureCode.banned;
    default:
      return FailureCode.unknown;
  }
}

DateTime tsToDate(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();
