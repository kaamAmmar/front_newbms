part of 'global_bloc.dart';

@immutable
sealed class GlobalEvent {}

class GlobalLoadUserDataEvent extends GlobalEvent{
   GlobalLoadUserDataEvent();
}
class GlobalfetchComplainWithBuildingIdEvent extends GlobalEvent{
  GlobalfetchComplainWithBuildingIdEvent();
}
