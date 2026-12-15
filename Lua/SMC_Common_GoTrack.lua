local SMC_Common_GoTrack = {}
SMC_Common_GoTrack.GoTrackHandleClass = _SP.MakeClass("Module/CommonSubModule/SubModule_GoTrack/ModuleSystem/lt_GTH_GoTrackHandle")
SMC_Common_GoTrack.GoTrackPrepareContextClass = _SP.MakeClass("Module/CommonSubModule/SubModule_GoTrack/ModuleSystem/lt_GoTrackPrepareContext")
SMC_Common_GoTrack.GoTrackAssignContextClass = _SP.MakeClass("Module/CommonSubModule/SubModule_GoTrack/ModuleSystem/lt_GoTrackAssignContext")
SMC_Common_GoTrack.HandleState = {
  Wait = 0,
  Prepare = 1,
  Start = 2
}
return SMC_Common_GoTrack
