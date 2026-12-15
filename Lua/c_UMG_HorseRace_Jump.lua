local c_UMG_HorseRace_Jump = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Jump:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Skills_Button_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Skills_Button_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.UMG_Skills_Button_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_Skills_Button_Skills_Combo_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Skills_Button_UMG_InputPrompt_Txt_Key_Text = ""
  self.WidgetBinding.UMG_Skills_Button_CD_Time_Text = ""
  self.WidgetBinding.UMG_Skills_Button_CD_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Skills_Button_Image_Disable_Visibility = UE.ESlateVisibility.Collapsed
  self.bInJumpCD = false
  self.bCanJump = true
  if self.WidgetBP.UMG_Skills_Button and self.WidgetBP.UMG_Skills_Button.Image_CD then
    self.DynamicMaterial_CD = self.WidgetBP.UMG_Skills_Button.Image_CD:GetDynamicMaterial()
  end
  self.InputHandleList = {}
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  if self.HorseRaceGameplayModule then
    self.HintAreaStateChangedHandle = self.HorseRaceGameplayModule:RegisterHintAreaStateChanged(self, self.OnHintAreaStateChanged)
  end
  self.RaceCharacterManagerModule = self:GetOtherSubModule("RaceCharacterManager")
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
end

function c_UMG_HorseRace_Jump:OnUnInitialize()
  if self.HintAreaStateChangedHandle then
    self.HorseRaceGameplayModule:UnRegisterHintAreaStateChanged(self.HintAreaStateChangedHandle)
    self.HintAreaStateChangedHandle = nil
  end
end

function c_UMG_HorseRace_Jump:OnShow()
  local KeyText = "<InputTypeOnly Type=\"Keyboard\"><img id=\"C\"/></InputTypeOnly><InputTypeOnly Type=\"Gamepad\"><img id=\"Gamepad_FaceButton_Bottom\"/></InputTypeOnly>"
  self:SetWidgetLuaBindingValue("UMG_Skills_Button_UMG_InputPrompt_Txt_Key_Text", KeyText)
  self:RegisterInputEvent()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_HorseRace_Jump:OnHidden()
  self:UnRegisterInputEvent()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_HorseRace_Jump:OnCoreTick(DeltaTime)
  if self.DynamicMaterial_CD and self.RaceCharacterManagerModule then
    local bIsJumping = self.RaceCharacterManagerModule:GetCurrentRCIsManualJumping()
    if bIsJumping and not self.bInJumpCD then
      self.bInJumpCD = true
      self.WidgetBinding.UMG_Skills_Button_CD_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
    if self.bInJumpCD then
      local CurTime, MaxTime = self.RaceCharacterManagerModule:GetCurrentRCManualJumpCDInfo()
      if 0 == MaxTime then
        self.bInJumpCD = false
        self.WidgetBinding.UMG_Skills_Button_CD_Visibility = UE.ESlateVisibility.Collapsed
      else
        local Percent = CurTime / MaxTime
        self.DynamicMaterial_CD:SetScalarParameterValue("Percent", Percent)
        self:SetWidgetLuaBindingValue("UMG_Skills_Button_CD_Time_Text", string.format("%.1fs", CurTime))
        if Percent <= 0 then
          self.bInJumpCD = false
          self.WidgetBinding.UMG_Skills_Button_CD_Visibility = UE.ESlateVisibility.Collapsed
        end
      end
    end
    local CanJump = self.RaceCharacterManagerModule:GetCurrentRCCanManualJump()
    if CanJump ~= self.bCanJump then
      self.bCanJump = CanJump
      if self.bCanJump then
        self.WidgetBinding.UMG_Skills_Button_Image_Disable_Visibility = UE.ESlateVisibility.Collapsed
      else
        self.WidgetBinding.UMG_Skills_Button_Image_Disable_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      end
    end
  end
end

function c_UMG_HorseRace_Jump:RegisterInputEvent()
  if not self.InputSystemModule then
    return
  end
  self.InputHandleList = {}
  local InputKeyList = {
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_C,
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B
  }
  for _, InputLogicKey in pairs(InputKeyList) do
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, InputLogicKey, UE.ESPInputTriggerType.Pressed, self, self.OnPressKeyOfJump)
  end
end

function c_UMG_HorseRace_Jump:UnRegisterInputEvent()
  if not self.InputSystemModule then
    return
  end
  for _, InputHandle in pairs(self.InputHandleList) do
    self.InputSystemModule:UnBindLogicKeyEvent(InputHandle)
  end
  self.InputHandleList = {}
end

function c_UMG_HorseRace_Jump:OnPressKeyOfJump()
  if not self.bCanJump and self.WidgetBP.UMG_Skills_Button then
    local Args = {
      WidgetBP = self.WidgetBP.UMG_Skills_Button,
      AnimationName = "Unusable_In"
    }
    self:PlayUserWidgetAnimation(Args)
  end
end

function c_UMG_HorseRace_Jump:OnHintAreaStateChanged(bShouldJump)
  _SP.Logger.Log("c_UMG_HorseRace_Jump:OnHintAreaStateChanged", bShouldJump)
  if not self.WidgetBP.UMG_Skills_Button or not self.WidgetBP.UMG_Skills_Button.Skills_Combo then
    return
  end
  if bShouldJump then
    self.WidgetBinding.UMG_Skills_Button_Skills_Combo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_Skills_Button.Skills_Combo, "Combo_Out")
    local Args = {
      WidgetBP = self.WidgetBP.UMG_Skills_Button.Skills_Combo,
      AnimationName = "Combo_In",
      EventName = "Combo_In_OnAnimationEnd"
    }
    self:PlayUserWidgetAnimation(Args)
  else
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_Skills_Button.Skills_Combo, "Combo_In")
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_Skills_Button.Skills_Combo, "Combo_Loop")
    local Args = {
      WidgetBP = self.WidgetBP.UMG_Skills_Button.Skills_Combo,
      AnimationName = "Combo_Out",
      EventName = "Combo_Out_OnAnimationEnd"
    }
    self:PlayUserWidgetAnimation(Args)
  end
end

function c_UMG_HorseRace_Jump:Combo_In_OnAnimationEnd()
  if not self.WidgetBP.UMG_Skills_Button or not self.WidgetBP.UMG_Skills_Button.Skills_Combo then
    return
  end
  local Args = {
    WidgetBP = self.WidgetBP.UMG_Skills_Button.Skills_Combo,
    AnimationName = "Combo_Loop",
    AnimationParams = {NumLoopsToPlay = 0}
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_HorseRace_Jump:Combo_Out_OnAnimationEnd()
  self.WidgetBinding.UMG_Skills_Button_Skills_Combo_Visibility = UE.ESlateVisibility.Collapsed
end

return c_UMG_HorseRace_Jump
