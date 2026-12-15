local SMC_Common_ProjectionPuzzle = {}
SMC_Common_ProjectionPuzzle.PuzzleState = {
  Invalid = 0,
  CameraAnimation = 1,
  Playing = 2,
  Paused = 3,
  Settling = 4,
  Settled = 5
}
SMC_Common_ProjectionPuzzle.PuzzleStateNameMap = {
  [SMC_Common_ProjectionPuzzle.PuzzleState.Invalid] = "Invalid",
  [SMC_Common_ProjectionPuzzle.PuzzleState.CameraAnimation] = "CameraAnimation",
  [SMC_Common_ProjectionPuzzle.PuzzleState.Playing] = "Playing",
  [SMC_Common_ProjectionPuzzle.PuzzleState.Paused] = "Paused",
  [SMC_Common_ProjectionPuzzle.PuzzleState.Settling] = "Settling",
  [SMC_Common_ProjectionPuzzle.PuzzleState.Settled] = "Settled"
}
SMC_Common_ProjectionPuzzle.HUDWidgetName = "UMG_ProjectionPuzzle_HUD"
SMC_Common_ProjectionPuzzle.CameraTargetInstanceID = nil
SMC_Common_ProjectionPuzzle.CameraFOV = nil
SMC_Common_ProjectionPuzzle.CameraRelativeLocation = nil
SMC_Common_ProjectionPuzzle.CameraRelativeRotation = nil
SMC_Common_ProjectionPuzzle.CameraBlendInTime = 0
SMC_Common_ProjectionPuzzle.CameraBlendOutTime = 0
return SMC_Common_ProjectionPuzzle
