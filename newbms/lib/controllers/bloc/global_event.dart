part of 'global_bloc.dart';

@immutable
sealed class GlobalEvent {}

class GlobalLoadUserDataEvent extends GlobalEvent{
   GlobalLoadUserDataEvent();
}
class GlobalfetchComplainWithBuildingIdEvent extends GlobalEvent{
  GlobalfetchComplainWithBuildingIdEvent();
}
class GlobalfetchvisitorWithBuildingIdEvent extends GlobalEvent{
  GlobalfetchvisitorWithBuildingIdEvent();
}
class GlobalfetchleaveWithUserIdEvent extends GlobalEvent{
 GlobalfetchleaveWithUserIdEvent();

}
class GlobalfetchfloorWithBuildingIdEvent extends GlobalEvent{
  GlobalfetchfloorWithBuildingIdEvent();
}
class  GlobalfetchUniteWithBuildingIdEvent  extends GlobalEvent{
  GlobalfetchUniteWithBuildingIdEvent();
}
class  GlobalfetchOwnerWithBuildingIdEvent  extends GlobalEvent{
  GlobalfetchOwnerWithBuildingIdEvent();
}