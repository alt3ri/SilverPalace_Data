local c_UMG_Scenario_CustomizedOpt = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local QTEUIType = {
  Interaction = "Scenario_Customize_Interaction",
  Letter = "Scenario_Customize_letter",
  Letter2 = "Scenario_Customize_letter_2",
  InteractingObject = "Scenario_Custom_InteractingObject"
}

local function UnregisterQTESkip(Controller)
  local Handle = Controller.OnQTESkipHandle
  if Handle then
    Controller.OnQTESkipHandle = nil
    Controller.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(Handle)
  end
end

local function StartOpeningTimer(Controller, Time, Callback)
  local Generation = Controller.Scenario3DOpenGeneration
  local bRequiresOpen = Controller.bLastOpenedAs3DUI
  Controller.ViewModel:StartTimer_Callback(Time, Controller, function(TimerController)
    if Generation == TimerController.Scenario3DOpenGeneration and (not bRequiresOpen or TimerController.IsOpen) then
      Callback(TimerController)
    end
  end, {})
end

function c_UMG_Scenario_CustomizedOpt:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    Customize_SRTxt_PlatformKey = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Customize_OptTxt6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScenarioCustomInteractingObject_SPRichTextBlock_114_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScenarioCustomInteractingObject_TextBlock_Action_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_122_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_122_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScenarioCustomInteractingObject_Overlay_Choose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScenarioCustomInteractingObject_Overlay_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScenarioCustomInteractingObject_Overlay_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScenarioCustomInteractingObject_SPRichTextBlock_114_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_CustomizedOpt:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnShow")
  self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = self
end

function c_UMG_Scenario_CustomizedOpt:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnHidden")
  if self.ParentSubModule.SubSystems.ScenarioUISys.QTEController == self then
    self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = nil
  end
end

function c_UMG_Scenario_CustomizedOpt:OnHide_ControllerBase()
  local BToHide = self.bIsShow == true
  if BToHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey)
    self:OnHidden()
    self:CallSubControllerFunction("OnHide_ControllerBase")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    self:StopAnimation("Common_In")
    self:StopAnimation("Common_Loop")
    if nil ~= Wap then
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_In")
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_Loop")
    end
    self.CurrentInAnimationPlayState = "None"
    self:Common_Out_OnAnimationEnd()
  end
end

function c_UMG_Scenario_CustomizedOpt:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnUnInitialize")
  self.Scenario3DOpenGeneration = (self.Scenario3DOpenGeneration or 0) + 1
  self.bLastOpenedAs3DUI = nil
  self.bOpenedAs3DUI = false
  self.Opened3DUIInstanceID = nil
  self.IsOpen = false
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  UnregisterQTESkip(self)
  c_UMG_Scenario_CustomizedOpt.Super.OnUnInitialize(self)
end

function c_UMG_Scenario_CustomizedOpt:OnOpenScenarioWidget(OpenData, UIInstanceID)
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnOpenScenarioWidget")
  UnregisterQTESkip(self)
  local bIs3DUI = OpenData and OpenData.bIs3DUI and true or false
  if bIs3DUI or self.bLastOpenedAs3DUI then
    self.Scenario3DOpenGeneration = (self.Scenario3DOpenGeneration or 0) + 1
  end
  local Generation = self.Scenario3DOpenGeneration
  self.bLastOpenedAs3DUI = bIs3DUI
  self.bOpenedAs3DUI = bIs3DUI
  self.Opened3DUIInstanceID = bIs3DUI and UIInstanceID or nil
  self.IsOpen = false
  self.CurUIType = nil
  if self.WidgetBP then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
    self.IsOpen = true
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
    if Generation ~= self.Scenario3DOpenGeneration or bIs3DUI and not self.IsOpen then
      return
    end
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      self.OpenData = OpenData
      if OpenData.UIType and OpenData.UIType ~= "" then
        self.CurUIType = OpenData.UIType
        self:InitData(OpenData)
        self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
      end
      if OpenData and OpenData.TextCount and "" ~= OpenData.TextCount then
        OpenData.TextCount = tonumber(OpenData.TextCount)
        self:InitText(OpenData)
      end
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.CurUIType and self.CurUIType == QTEUIType.Letter then
        if self.WidgetBP.ScenarioCustomInteractingObject then
          self.WidgetBP.ScenarioCustomInteractingObject:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        local AnimEndTime = 2
        StartOpeningTimer(self, AnimEndTime, self.Common_In_AnimationPlayEnd)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
      else
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
      end
      if self.WidgetBP.Common_Loop then
        local AnimEndTime = self.WidgetBP.Common_In:GetEndTime()
        StartOpeningTimer(self, AnimEndTime, self.PlayLoopAnim)
      end
    end
  end
end

function c_UMG_Scenario_CustomizedOpt:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:CloseScenarioWidget")
  local UIInstanceID = self.bOpenedAs3DUI and self.Opened3DUIInstanceID
  if self.bOpenedAs3DUI then
    self.IsOpen = false
  end
  self.bOpenedAs3DUI = false
  self.Opened3DUIInstanceID = nil
  UnregisterQTESkip(self)
  if UIInstanceID then
    self:Destroy3DUI(UIInstanceID)
  end
end

function c_UMG_Scenario_CustomizedOpt:Common_In_AnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:Common_In_AnimationPlayEnd")
  if self.WidgetBP.ScenarioCustomInteractingObject then
    self.WidgetBP.ScenarioCustomInteractingObject:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.ScenarioCustomInteractingObject:PlayAnimation(self.WidgetBP.ScenarioCustomInteractingObject.Common_In)
  end
end

function c_UMG_Scenario_CustomizedOpt:InitData(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:InitData")
  if OpenData.UIType == QTEUIType.Interaction then
    if OpenData.OptDescriptionTextID and OpenData.OptDescriptionTextID ~= "" then
      local TxtId = OpenData.OptDescriptionTextID
      self:SetWidgetLuaBindingScenarioLocalized("Customize_OptTxt1", tonumber(TxtId))
    end
  elseif OpenData.UIType == QTEUIType.Letter then
    if OpenData.OptDescriptionTextID and OpenData.OptDescriptionTextID ~= "" then
      local TxtId = OpenData.OptDescriptionTextID
      self:SetWidgetLuaBindingScenarioLocalized("Customize_OptTxt1", tonumber(TxtId))
    end
    if OpenData.OptionText and "" ~= OpenData.OptionText then
      local TxtId = OpenData.OptionText
      self:SetWidgetLuaBindingScenarioLocalized("ScenarioCustomInteractingObject_TextBlock_Action_Text", tonumber(TxtId))
    end
  elseif OpenData.UIType == QTEUIType.Letter2 and OpenData.TextContinue and "" ~= OpenData.TextContinue then
    local TxtId = OpenData.TextContinue
    self:SetWidgetLuaBindingScenarioLocalized("Customize_OptTxt4", tonumber(TxtId))
  end
end

function c_UMG_Scenario_CustomizedOpt:InitText(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:InitText")
  for i = 1, InOpenData.TextCount do
    if InOpenData["Content" .. i] then
      local TxtId = InOpenData["Content" .. i]
      local VmVarName = "Customize_OptTxt" .. tostring(i)
      self:SetWidgetLuaBindingScenarioLocalized(VmVarName, tonumber(TxtId))
    end
  end
end

function c_UMG_Scenario_CustomizedOpt:OnPressedOptBtn_InterAct()
  if self.WidgetBP then
    self.WidgetBP:PlayAnimation(self.WidgetBP.BtnSwitch_Click)
  end
end

function c_UMG_Scenario_CustomizedOpt:OnReleaseOptBtn_InterAct()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnReleaseOptBtn_InterAct")
  if self.WidgetBP then
    self:AnimClickPlayEnd()
  end
end

function c_UMG_Scenario_CustomizedOpt:OnHoveredOptBtn_InterAct()
  if self.WidgetBP and self.WidgetBP.BtnSwitch_Hover then
    self.WidgetBP:PlayAnimation(self.WidgetBP.BtnSwitch_Hover)
  end
end

function c_UMG_Scenario_CustomizedOpt:OnUnhoveredOptBtn_InterAct()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.BtnSwitch_Unhover then
    self.WidgetBP:PlayAnimation(self.WidgetBP.BtnSwitch_Unhover)
  end
end

function c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnPressed")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ScenarioCustomInteractingObject and self.WidgetBP.ScenarioCustomInteractingObject.Anim_Press then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnPressed - PlayAudioAt2DSync 14360")
    _SP.AudioUtil.PlayAudioAt2DSync(14359)
    self.WidgetBP.ScenarioCustomInteractingObject:PlayAnimation(self.WidgetBP.ScenarioCustomInteractingObject.Anim_Press)
  end
end

function c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnClicked")
end

function c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnReleased")
  if self.bLastOpenedAs3DUI and not self.IsOpen then
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ScenarioCustomInteractingObject and self.WidgetBP.ScenarioCustomInteractingObject.Anim_Release then
    local AnimEndTime = self.WidgetBP.ScenarioCustomInteractingObject.Anim_Release:GetEndTime()
    StartOpeningTimer(self, AnimEndTime, self.ScenarioCustomInteractingObject_Button_Item_ReleaseAnimationPlayEnd)
    self.WidgetBP.ScenarioCustomInteractingObject:PlayAnimation(self.WidgetBP.ScenarioCustomInteractingObject.Anim_Release)
  end
end

function c_UMG_Scenario_CustomizedOpt:ScenarioCustomInteractingObject_Button_Item_ReleaseAnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:ScenarioCustomInteractingObject_Button_Item_ReleaseAnimationPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ScenarioCustomInteractingObject then
    self:AnimClickPlayEnd()
  end
end

function c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnHovered()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnHovered")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ScenarioCustomInteractingObject and self.WidgetBP.ScenarioCustomInteractingObject.Hover_In then
    self.WidgetBP.ScenarioCustomInteractingObject:PlayAnimation(self.WidgetBP.ScenarioCustomInteractingObject.Hover_In)
  end
end

function c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnUnhovered()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:BindEvent_ScenarioCustomInteractingObject_Button_Item_OnUnhovered")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ScenarioCustomInteractingObject and self.WidgetBP.ScenarioCustomInteractingObject.Hover_Out then
    self.WidgetBP.ScenarioCustomInteractingObject:PlayAnimation(self.WidgetBP.ScenarioCustomInteractingObject.Hover_Out)
  end
end

function c_UMG_Scenario_CustomizedOpt:OnPressedOptBtn_Letter_2()
end

function c_UMG_Scenario_CustomizedOpt:OnReleaseOptBtn_Letter_2()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnReleaseOptBtn_Letter_2")
  if self.WidgetBP then
    self:AnimClickPlayEnd()
  end
end

function c_UMG_Scenario_CustomizedOpt:AnimClickPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:AnimClickPlayEnd")
  self:PlayAnimOut()
end

function c_UMG_Scenario_CustomizedOpt:PlayLoopAnim()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:PlayLoopAnim")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Loop then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Loop, 0, 0)
  end
end

function c_UMG_Scenario_CustomizedOpt:PlayAnimOut()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:PlayAnimOut")
  if self.WidgetBP and self.IsOpen then
    local Generation = self.Scenario3DOpenGeneration
    self.IsOpen = false
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    if Generation ~= self.Scenario3DOpenGeneration then
      return
    end
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
    if Generation ~= self.Scenario3DOpenGeneration then
      return
    end
    if AnimEndTime > 0 then
      self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, table.pack(Generation))
    else
      self:AnimCommonOutPlayEnd(Generation)
    end
  end
end

function c_UMG_Scenario_CustomizedOpt:AnimCommonOutPlayEnd(Generation)
  if Generation ~= self.Scenario3DOpenGeneration then
    return
  end
  self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
  if Generation == self.Scenario3DOpenGeneration and self.WidgetBP and self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:AnimCommonOutPlayEnd")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_CustomizedOpt:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedOpt:OnQTESkip")
  local Generation = self.Scenario3DOpenGeneration
  if self.bOpenedAs3DUI then
    self.IsOpen = false
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Generation ~= self.Scenario3DOpenGeneration then
    return
  end
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  if Generation == self.Scenario3DOpenGeneration then
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
  end
end

function c_UMG_Scenario_CustomizedOpt:LK_Key_F_OnKeyPressed()
  if self.WidgetBP and self.IsOpen then
    local AnimEndTime = self.WidgetBP.BtnSwitch_Click:GetEndTime()
    StartOpeningTimer(self, AnimEndTime, self.AnimClickPlayEnd)
    self.WidgetBP:PlayAnimation(self.WidgetBP.BtnSwitch_Click)
    local ClickedAudioID
    if self.CurUIType == QTEUIType.Interaction then
      ClickedAudioID = self.WidgetBP.Hotkey_OnClicked
    elseif self.CurUIType == QTEUIType.Letter then
      ClickedAudioID = self.WidgetBP.Hotkey_OnClicked
    elseif self.CurUIType == QTEUIType.Letter2 then
      ClickedAudioID = self.WidgetBP.Hotkey_OnClicked
    elseif self.CurUIType == QTEUIType.InteractingObject then
    end
    if ClickedAudioID and 0 ~= ClickedAudioID then
      _SP.AudioUtil.PlayAudioAt2DSync(ClickedAudioID)
    end
  end
end

function c_UMG_Scenario_CustomizedOpt:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_L then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    return false
  end
  if self.CurUIType == QTEUIType.Interaction and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    return false
  end
  if not self.WidgetBP:IsVisible() then
    return false
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  local IsConfirmKey = UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F
  if IsConfirmKey and ScenarioUISys.bIsReviewOpened == true then
    return true
  end
  if IsConfirmKey and not IsPressed then
    self:LK_Key_F_OnKeyPressed()
    return true
  end
  return true
end

function c_UMG_Scenario_CustomizedOpt:OnInputDeviceChanged(DeviceType)
  local SRTxt_PlatformKeyStr = ""
  if 1 == DeviceType then
    SRTxt_PlatformKeyStr = "<img id=\"F\"/>"
    local InteractKey = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.Interact)
    if InteractKey and "" ~= InteractKey and "None" ~= InteractKey then
      SRTxt_PlatformKeyStr = "<img id=\"" .. InteractKey .. "\"/>"
    end
  elseif 2 == DeviceType then
    SRTxt_PlatformKeyStr = "<img id=\"Gamepad_FaceButton_Bottom\"/>"
  end
  if self.CurUIType == QTEUIType.Interaction then
    self:SetWidgetLuaBindingValue("Customize_SRTxt_PlatformKey", SRTxt_PlatformKeyStr)
    if self.WidgetBP.Key_Interaction then
      self.WidgetBP.Key_Interaction:SetText(SRTxt_PlatformKeyStr)
    end
  elseif self.CurUIType == QTEUIType.Letter then
    self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_SPRichTextBlock_114_Text", SRTxt_PlatformKeyStr)
    if 1 == DeviceType then
      _SP.Logger.Log("[Linc][Scenario][QTEUI] c_UMG_Scenario_CustomizedOpt:OnInputDeviceChanged --- Letter --- DeviceType == 1")
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Choose_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Hover_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Focus_Visibility", UE.ESlateVisibility.Collapsed)
    elseif 2 == DeviceType then
      _SP.Logger.Log("[Linc][Scenario][QTEUI] c_UMG_Scenario_CustomizedOpt:OnInputDeviceChanged --- Letter --- DeviceType == 2")
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Choose_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Hover_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Focus_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    elseif 3 == DeviceType then
      _SP.Logger.Log("[Linc][Scenario][QTEUI] c_UMG_Scenario_CustomizedOpt:OnInputDeviceChanged --- Letter --- DeviceType == 3")
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Choose_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Hover_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ScenarioCustomInteractingObject_Overlay_Focus_Visibility", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("Customize_SRTxt_PlatformKey", SRTxt_PlatformKeyStr)
  end
end

return c_UMG_Scenario_CustomizedOpt
