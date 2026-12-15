local SMC_Common_RomanticDate = {}
SMC_Common_RomanticDate.WidgetPanelList = {}
SMC_Common_RomanticDate.SystemDisabledToastID = 1000200007
SMC_Common_RomanticDate.NpcOccupiedToastID = 1951000143
SMC_Common_RomanticDate.ActionFailedToastID = 1951000137
SMC_Common_RomanticDate.SpawnNpcFailedToastID = 1951000185
SMC_Common_RomanticDate.ExitFailedToastID = 1951000186
SMC_Common_RomanticDate.RomanticDateFlowState = {
  None = 0,
  ReqEnter = 1,
  PrepareStart = 2,
  Start = 3,
  Processing = 4,
  ReqExit = 5,
  PrepareFinish = 6,
  Finish = 7,
  Max = 8
}
SMC_Common_RomanticDate.WaitingElements = {
  SwitchCharacter = 1,
  LoadNPC = 2,
  HandleTask = 4
}
SMC_Common_RomanticDate.RelyOnBindKeys = {
  _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F,
  _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space,
  _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A
}
SMC_Common_RomanticDate.ExitRomanticDateReason = {
  BeyondFollowDistance = 1,
  PlayerOperation = 2,
  NPCOccupancy = 3,
  StuckEscape = 4,
  AssistantSeqPerformOver = 5
}
SMC_Common_RomanticDate.RomanticDateTransitionStyleID = 5
SMC_Common_RomanticDate.RomanticDateTransitionBlackBoardDuration = 0.2
SMC_Common_RomanticDate.BlockSpecialMoveInHoldHand = {
  UE.ESPSpecialMoveFunction.StepCross,
  UE.ESPSpecialMoveFunction.HookMove,
  UE.ESPSpecialMoveFunction.Crouching,
  UE.ESPSpecialMoveFunction.Vaulting,
  UE.ESPSpecialMoveFunction.NarrowWalking,
  UE.ESPSpecialMoveFunction.SM_Mantle,
  UE.ESPSpecialMoveFunction.SM_RapidAscent,
  UE.ESPSpecialMoveFunction.SM_RapidDescent,
  UE.ESPSpecialMoveFunction.ShortCrouching,
  UE.ESPSpecialMoveFunction.SM_EnterFall
}
return SMC_Common_RomanticDate
