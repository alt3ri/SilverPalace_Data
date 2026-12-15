local SMC_Common_QuickWheel = {}
SMC_Common_QuickWheel.WheelSlot = {
  Main = "Main",
  Left = "Left",
  Right = "Right"
}
SMC_Common_QuickWheel.WheelDisplayType = {
  KeyboardMouse = "KeyboardMouse",
  Gamepad = "Gamepad"
}
SMC_Common_QuickWheel.Phase = {
  Closed = "Closed",
  Opening = "Opening",
  Enter = "Enter",
  Active = "Active",
  Fade = "Fade",
  Closing = "Closing"
}
SMC_Common_QuickWheel.InputDevice = {KeyboardMouse = 1, Gamepad = 2}
SMC_Common_QuickWheel.ActiveWheelSlots = {
  [SMC_Common_QuickWheel.InputDevice.KeyboardMouse] = {
    SMC_Common_QuickWheel.WheelSlot.Main
  },
  [SMC_Common_QuickWheel.InputDevice.Gamepad] = {
    SMC_Common_QuickWheel.WheelSlot.Main,
    SMC_Common_QuickWheel.WheelSlot.Left,
    SMC_Common_QuickWheel.WheelSlot.Right
  }
}
SMC_Common_QuickWheel.WheelPageColumn = {
  [SMC_Common_QuickWheel.WheelSlot.Main] = {
    "MainWheelIDList_1",
    "MainWheelIDList_2"
  },
  [SMC_Common_QuickWheel.WheelSlot.Left] = {
    "LeftWheelIDList_1",
    "LeftWheelIDList_2"
  },
  [SMC_Common_QuickWheel.WheelSlot.Right] = {
    "RightWheelIDList_1",
    "RightWheelIDList_2"
  }
}
return SMC_Common_QuickWheel
