local SMC_Common_Dealer = {}
SMC_Common_Dealer.PuzzleObjectID = 1
SMC_Common_Dealer.InitCameraEventName = "InitCamera"
SMC_Common_Dealer.CameraTrackData = {
  MaxDeltaYaw = 5,
  MaxDeltaPitch = 5,
  MaxAngleDeltaPerSecond = 30
}
SMC_Common_Dealer.FOVZoomData = {
  DeltaFOV = 20,
  IncreaseTime = 1,
  DecreaseTime = 0.5
}
SMC_Common_Dealer.CommandEvents = {
  HoldCard = "OnHoldCard",
  DealCard = "OnDealCard",
  TouchCharacter = "TouchCharacter",
  WinCard = "WinCard",
  DefeatCard = "DefeatCard",
  ResetAnim = "ResetAnim"
}
return SMC_Common_Dealer
