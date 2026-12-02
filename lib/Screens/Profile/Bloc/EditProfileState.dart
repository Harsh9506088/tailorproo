import 'package:equatable/equatable.dart';

import '../Data/Model/ProfileModel.dart';

enum EditProfileStatus { initial, submitting, success, failure }

class EditProfileState extends Equatable {
  const EditProfileState({
    this.status = EditProfileStatus.initial,
    this.profile,
    this.errorMessage,
  });

  final EditProfileStatus status;
  final ProfileModel? profile;
  final String? errorMessage;

  EditProfileState copyWith({
    EditProfileStatus? status,
    ProfileModel? profile,
    String? errorMessage,
  }) {
    return EditProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}