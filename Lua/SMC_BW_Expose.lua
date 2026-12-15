local SMC_BW_Expose = {}
SMC_BW_Expose.ObserveInfoClassPath = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/lt_BW_E_ObserveInfo")
SMC_BW_Expose.BarrageInfoClassPath = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/lt_BW_E_BarrageInfo")
SMC_BW_Expose.TurnInfoClassPath = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/lt_BW_E_TurnInfo")
SMC_BW_Expose.RegionBattlePoolClassPath = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/ModuleSystem/lt_BW_E_RegionBattlePool")
SMC_BW_Expose.CheckRegionInterval = 1.0
SMC_BW_Expose.BarragePosMap = {
  "ObserveItem_1",
  "ObserveItem_2",
  "ObserveItem_3"
}
SMC_BW_Expose.AudioEventIDMap = {
  Sys_UI_Interact_Screen_Unmask_Info_Normal = 14019,
  Sys_UI_Interact_Screen_Unmask_Info_Mark = 14020,
  Sys_UI_Interact_Screen_Unmask_PCT_LP = 14021,
  Sys_UI_Interact_Screen_Unmask_Safe = 14025,
  AKE_Stop_Sys_UI_Interact_Screen_Unmask_PCT_LP = 14027
}
return SMC_BW_Expose
