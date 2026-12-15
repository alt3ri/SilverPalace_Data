local c_UMG_CharacterTutorial_SkillsList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local StaticLogicKey2InputActionMap = {
  LK_Key_Mouse0 = "Attack",
  LK_Key_Mouse1 = "StrafeSkill",
  LK_Key_Q = "UltimateSkill",
  LK_Key_LeftShift = "Dodge",
  LK_Key_1 = "ChangeRole1",
  LK_Key_2 = "ChangeRole2",
  LK_Key_3 = "ChangeRole3",
  LK_Key_4 = "ChangeRole4",
  LK_Key_Mouse2 = "ForceLock",
  LK_Key_Escape = "FightPause",
  LK_Key_F = "Execute",
  LK_Key_Space = "QTEAction",
  LK_Key_E = "SelfSkill"
}
local HoldState = {
  Holding = 1,
  Release = 2,
  None = 3
}

function c_UMG_CharacterTutorial_SkillsList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPScrollBox_Skills_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterTutorialUISystem
  self.UISystem.OnEventHoldTime:Bind(self, self.UpdateHoldPercent)
  self.OnGroupUpdatePreHandle = self.UISystem:RegisterOnGroupUpdatePre(self, self.OnGroupUpdatePre)
  self.OnGroupUpdateHandle = self.UISystem:RegisterOnGroupUpdate(self, self.OnGroupUpdate)
  self.OnStepUpdateHandle = self.UISystem:RegisterOnStepUpdate(self, self.OnStepUpdate)
  self.OnStepStateUpdateHandle = self.UISystem:RegisterOnStepStateUpdate(self, self.OnStepStateUpdate)
  self.OnToastActiveHandle = self.UISystem:RegisterOnToastActive(self, self.OnToastActive)
  self.StepListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Skills.BP_OnEntryInitialized, self, self.OnEntryStepListInitialized)
  self.StepListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Skills.BP_OnEntryReleased, self, self.OnEntryStepListReleased)
  self.StepListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Skills.BP_OnListInitFinished, self, self.OnEntryStepListFinished)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TutorialStepList = {}
  self.prePercent = 0
  self.HoldState = HoldState.None
  self.WaitResetList = {}
  self.WaitCorrectList = {}
  self.StepListGeneration = 0
end

function c_UMG_CharacterTutorial_SkillsList:OnUnInitialize()
  self.UISystem.OnEventHoldTime:UnBind()
  self.UISystem:UnRegisterOnGroupUpdatePre(self.OnGroupUpdatePreHandle)
  self.UISystem:UnRegisterOnGroupUpdate(self.OnGroupUpdateHandle)
  self.UISystem:UnRegisterOnStepUpdate(self.OnStepUpdateHandle)
  self.UISystem:UnRegisterOnStepStateUpdate(self.OnStepStateUpdateHandle)
  self.UISystem:UnRegisterOnToastActive(self.OnToastActiveHandle)
  if self.StepListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StepListHandle)
    self.StepListHandle = nil
  end
  if self.StepListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StepListReleasedHandle)
    self.StepListReleasedHandle = nil
  end
  if self.StepListFinishHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StepListFinishHandle)
    self.StepListFinishHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnShow()
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if self.GameSettingSubModule then
    self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  end
  self.SubModule_InputHubSystem = self:GetOtherSubModule("InputSystem")
  if self.SubModule_InputHubSystem ~= nil then
    self.Handle_InputStateChanged = self.SubModule_InputHubSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
  end
  self:RefreshBindKeyState(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterTutorial_SkillsList:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if nil ~= self.Handle_InputStateChanged and nil ~= self.SubModule_InputHubSystem then
    self.SubModule_InputHubSystem:UnRegisterOnInputStateChanged(self.Handle_InputStateChanged)
    self.Handle_InputStateChanged = nil
  end
end

function c_UMG_CharacterTutorial_SkillsList:UpdateHoldPercent(index, percent)
  if self.preIndex == index and self.prePercent >= 1 then
    return
  end
  local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(index - 1)
  if curWidget then
    if percent > self.prePercent and self.HoldState ~= HoldState.Holding then
      _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateHoldPercent Holding HoldState %s", self.HoldState)
      curWidget.UMG_Skills_Button.VX_ChargeUp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      curWidget.UMG_Skills_Button:StopAnimation(curWidget.UMG_Skills_Button.Release_In)
      self.HoldState = HoldState.Holding
    elseif percent < self.prePercent and self.HoldState ~= HoldState.Release then
      _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateHoldPercent Release HoldState %s", self.HoldState)
      curWidget.UMG_Skills_Button.VX_ChargeUp:SetVisibility(UE.ESlateVisibility.Collapsed)
      curWidget.UMG_Skills_Button:PlayAnimation(curWidget.UMG_Skills_Button.Release_In)
      self.HoldState = HoldState.Release
    elseif percent == self.prePercent and self.HoldState ~= HoldState.None then
      _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateHoldPercent other HoldState %s", self.HoldState)
      curWidget.UMG_Skills_Button.VX_ChargeUp:SetVisibility(UE.ESlateVisibility.Collapsed)
      curWidget.UMG_Skills_Button:StopAnimation(curWidget.UMG_Skills_Button.Release_In)
      self.HoldState = HoldState.None
    end
    local UltimateMat = curWidget.UMG_Skills_Button.Img_CD_Progress:GetDynamicMaterial()
    if UltimateMat then
      UltimateMat:SetScalarParameterValue("Percent", percent)
    end
    local NiagaraComponent = curWidget.UMG_Skills_Button.Par_Circle_Handle:GetNiagaraComponent()
    if NiagaraComponent then
      NiagaraComponent:SetFloatParameter("percentage", percent)
    end
    if percent > 0 and percent < 1 then
      curWidget.UMG_Skills_Button.Par_Circle_Handle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      curWidget.UMG_Skills_Button.Par_Circle_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.prePercent = percent
  self.preIndex = index
end

function c_UMG_CharacterTutorial_SkillsList:UpdateGroupInfo()
  local StepList = self.UISystem:GetCurGroupStepList()
  if not StepList then
    return
  end
  self.TutorialStepList = self:RebuildStepList(StepList)
  local TutorialStepListLength = #self.TutorialStepList
  self:InvalidateStepHandshake()
  self.WidgetBP.UniFallView_Skills:BP_SetListItems(TutorialStepListLength)
  self.TutorialStepListLength = TutorialStepListLength
end

function c_UMG_CharacterTutorial_SkillsList:RebuildStepList(TutorialStepList)
  local newTutorialStepList = {}
  for k, v in pairs(TutorialStepList) do
    newTutorialStepList[#newTutorialStepList + 1] = {ID = k, Data = v}
  end
  table.sort(newTutorialStepList, function(a, b)
    return a.ID < b.ID
  end)
  return newTutorialStepList
end

function c_UMG_CharacterTutorial_SkillsList:OnEntryStepListInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.UMG_Skills_Button.Button_HeadItem:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:StopAllAnimations()
    Widget:PlayAnimation(Widget.Reset)
    local TutorialStep = self.TutorialStepList and self.TutorialStepList[Index]
    if not TutorialStep then
      return
    end
    local StepConfig = TutorialStep.Data.TutorialStepConfig
    if StepConfig.BottomCommandDesc then
      Widget.Text_Method:SetText(_SP.MultiLanguageManager:GetLanguageTransData(StepConfig.BottomCommandDesc))
      Widget.Img_MethodBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Text_Method:SetText("")
      Widget.Img_MethodBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if StepConfig.TopCommandDesc then
      Widget.Text_Skills:SetText(_SP.MultiLanguageManager:GetLanguageTransData(StepConfig.TopCommandDesc))
      Widget.Img_SkillsBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Text_Skills:SetText("")
      Widget.Img_SkillsBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Touch then
      Widget.Key_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.Key_InputPrompt:NativeSetText(self:MatchActionImg(StaticLogicKey2InputActionMap[StepConfig.CommandIcon]))
      Widget.Key_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if StepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Press then
      Widget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Panel_CD_PC:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Img_CD_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Par_Circle_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    elseif StepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Release then
      Widget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Panel_CD_PC:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Img_CD_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Par_Circle_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
    elseif StepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Hold then
      Widget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.UMG_Skills_Button.Panel_CD_PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.UMG_Skills_Button.Img_CD_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.UMG_Skills_Button.Par_Circle_Handle:SetVisibility(UE.ESlateVisibility.Collapsed)
      local UltimateMat = Widget.UMG_Skills_Button.Img_CD_Progress:GetDynamicMaterial()
      if UltimateMat then
        UltimateMat:SetScalarParameterValue("Percent", 0)
      end
    end
    if Index == #self.TutorialStepList then
      Widget.Img_Line01:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Line02:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Line03:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Line04:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local showLineIndex = Index % 4
      Widget.Img_Line01:SetVisibility(1 == showLineIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget.Img_Line02:SetVisibility(2 == showLineIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget.Img_Line03:SetVisibility(3 == showLineIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget.Img_Line04:SetVisibility(0 == showLineIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    self.IconLoader:LoadIcon(self:MatchSkillIcon(StepConfig.SkillIcon), self, self.OnListLoadIcon, self.WidgetBP.UniFallView_Skills, Index, "Image_Icon")
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnEntryStepListReleased(DelegateID, Index, Widget)
  Index = Index + 1
end

function c_UMG_CharacterTutorial_SkillsList:OnEntryStepListFinished(DelegateID)
  local curIndex = self.UISystem:GetCurStepIndex()
  self:ScrollToStep(curIndex > 0 and curIndex or 1)
end

function c_UMG_CharacterTutorial_SkillsList:PlayAnimationWithCallback(curWidget, AnimName, CallbackFunc, CallbackParams)
  local Args = {
    WidgetBP = curWidget,
    AnimationName = AnimName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    },
    LuaObject = self,
    Callback = CallbackFunc,
    CallbackParams = CallbackParams
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_CharacterTutorial_SkillsList:ScrollToStep(curStepIndex)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: ScrollToCurStep curStep is %s", curStepIndex)
  local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(curStepIndex - 1)
  if curWidget then
    self.WidgetBP.SPScrollBox_Skills:SPScrollWidgetIntoView(curWidget, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function c_UMG_CharacterTutorial_SkillsList:UpdateAllStepSuccess(preIndex, hasFinishAnim)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateAllStepSuccess preStep is %s", preIndex)
  self:FinishAllStep(hasFinishAnim)
end

function c_UMG_CharacterTutorial_SkillsList:InvalidateStepHandshake()
  self.StepListGeneration = (self.StepListGeneration or 0) + 1
  self.WaitResetList = {}
  self.WaitCorrectList = {}
end

function c_UMG_CharacterTutorial_SkillsList:ClearStepList()
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: ClearStepList")
  self:InvalidateStepHandshake()
  self.WidgetBP.UniFallView_Skills:BP_ResetItems(0)
end

function c_UMG_CharacterTutorial_SkillsList:FinishAllStep(hasFinishAnim)
  self:ClearStepList()
  if hasFinishAnim then
    self.ViewModel:OpenWidget("CharacterTutorialToastGroup")
  end
end

function c_UMG_CharacterTutorial_SkillsList:UpdateStepIndex(preIndex, curIndex)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepIndex curStep is %s", curIndex)
  if curIndex < preIndex then
    self:UpdatePreStep(preIndex)
  end
  self:UpdateCurStep(curIndex)
end

function c_UMG_CharacterTutorial_SkillsList:UpdateStepSuccess()
  local curStepIndex = self.UISystem.curStepIndex
  if not curStepIndex or curStepIndex <= 0 then
    _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepSuccess With Error curStep %s", curStepIndex)
    return
  end
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepSuccess curStep %s", curStepIndex)
  local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(curStepIndex - 1)
  if curWidget then
    curWidget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget:StopAllAnimations()
    self:PlayAnimationWithCallback(curWidget, "Correct", self.CorrectCallback, {
      curStepIndex,
      self.StepListGeneration
    })
  end
end

function c_UMG_CharacterTutorial_SkillsList:CorrectCallback(curIndex, Generation)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: CorrectCallback curStep is %s", curIndex)
  if nil ~= Generation and Generation ~= self.StepListGeneration then
    return
  end
  if self.WaitCorrectList[curIndex] then
    local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(curIndex - 1)
    self:ConsumeStepReset(curIndex, curWidget)
    return
  end
  self.WaitResetList[curIndex] = true
end

function c_UMG_CharacterTutorial_SkillsList:UpdateStepFail()
  local curStepIndex = self.UISystem.curStepIndex
  if not curStepIndex or curStepIndex <= 0 then
    _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepFail With Error curStep %s", curStepIndex)
    return
  end
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepFail curStep %s", curStepIndex)
  local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(curStepIndex - 1)
  if curWidget then
    curWidget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget:StopAllAnimations()
    self:PlayAnimationWithCallback(curWidget, "Error", self.ResetStepState, {
      curStepIndex,
      self.StepListGeneration
    })
    local UltimateMat = curWidget.UMG_Skills_Button.Img_CD_Progress:GetDynamicMaterial()
    if UltimateMat then
      UltimateMat:SetScalarParameterValue("Percent", 0)
    end
    self.prePercent = 0
  end
end

function c_UMG_CharacterTutorial_SkillsList:ResetStepState(curIndex, Generation)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: ResetStepState curStep is %s", curIndex)
  if nil ~= Generation and Generation ~= self.StepListGeneration then
    return
  end
  if not self.UISystem.curStepIndex then
    return
  end
  if not self.TutorialStepList then
    return
  end
  for index = 1, #self.TutorialStepList do
    local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(index - 1)
    if curWidget then
      if not (not (index >= self.UISystem.curStepIndex) and curWidget:IsAnimationPlaying(curWidget.Correct)) or self.WaitResetList[index] then
        self:ConsumeStepReset(index, curWidget)
      else
        self.WaitCorrectList[index] = true
      end
    else
      self:ConsumeStepReset(index)
    end
  end
end

function c_UMG_CharacterTutorial_SkillsList:ConsumeStepReset(index, curWidget)
  self.WaitResetList[index] = nil
  self.WaitCorrectList[index] = nil
  if not curWidget then
    return
  end
  curWidget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
  curWidget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 1 ~= index then
    curWidget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local UltimateMat = curWidget.UMG_Skills_Button.Img_CD_Progress:GetDynamicMaterial()
  if UltimateMat then
    UltimateMat:SetScalarParameterValue("Percent", 0)
  end
  curWidget:StopAllAnimations()
  curWidget:PlayAnimation(curWidget.Reset)
end

function c_UMG_CharacterTutorial_SkillsList:UpdateStepIdle()
  local curStepIndex = self.UISystem.curStepIndex
  if not curStepIndex or curStepIndex <= 0 then
    _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepFail With Error curStep %s", curStepIndex)
    return
  end
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateStepIdle curStep is %s", curStepIndex)
end

function c_UMG_CharacterTutorial_SkillsList:UpdatePreStep(preIndex)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdatePreStep curStep is %s", preIndex)
  local preWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(preIndex - 1)
  if preWidget then
    preWidget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    preWidget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.Collapsed)
    preWidget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
    preWidget.UMG_Skills_Button.Skills_Combo:StopAnimation(preWidget.UMG_Skills_Button.Skills_Combo.Combo_Loop)
  end
end

function c_UMG_CharacterTutorial_SkillsList:UpdateCurStep(curIndex)
  _SP.Logger.LogFormat("c_UMG_CharacterTutorial_SkillsList: UpdateCurStep curStep is %s", curIndex)
  local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(curIndex - 1)
  if curWidget then
    curWidget.CanvasPanel_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget.CanvasPanel_Error:SetVisibility(UE.ESlateVisibility.Collapsed)
    curWidget.UMG_Skills_Button.Skills_Combo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget.UMG_Skills_Button.Skills_Combo:PlayAnimation(curWidget.UMG_Skills_Button.Skills_Combo.Combo_Loop, 0, 0)
  end
  self:ScrollToStep(curIndex > 0 and curIndex or 1)
  self.prePercent = 0
  self.HoldState = HoldState.None
end

function c_UMG_CharacterTutorial_SkillsList:OnGroupUpdatePre()
  self:SetWidgetLuaBindingValue("CanvasPanel_Root_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterTutorial_SkillsList:OnGroupUpdate(bTutorial)
  if bTutorial then
    if self.CurInputType and self.CurInputType == _SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuide then
      self:SetWidgetLuaBindingValue("CanvasPanel_Root_Visibility", UE.ESlateVisibility.Collapsed)
      return
    end
    self:SetWidgetLuaBindingValue("CanvasPanel_Root_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:UpdateGroupInfo()
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnStepUpdate(UpdateState, preIndex, curIndex)
  if "LastGroup" == UpdateState then
    self:UpdateAllStepSuccess(preIndex, false)
  elseif "LastStep" == UpdateState then
    self:UpdateAllStepSuccess(preIndex, true)
  elseif "Normal" == UpdateState then
    self:UpdateStepIndex(preIndex, curIndex)
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnStepStateUpdate(UpdateState)
  if "Success" == UpdateState then
    self:UpdateStepSuccess()
  elseif "Fail" == UpdateState then
    self:UpdateStepFail()
  elseif "Idle" == UpdateState then
    self:UpdateStepIdle()
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnToastActive(bActive)
  self:SetWidgetLuaBindingValue("SPScrollBox_Skills_Visibility", bActive and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterTutorial_SkillsList:RefreshBindKeyState(InputDeviceType)
  if not self.TutorialStepList then
    return
  end
  if self.GameSettingSubModule then
    if InputDeviceType == UE.EHardwareDevicePrimaryType.Touch then
      for index = 1, #self.TutorialStepList do
        local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(index - 1)
        if curWidget then
          local TutorialStep = self.TutorialStepList[index]
          local StepConfig = TutorialStep.Data.TutorialStepConfig
          curWidget.Key_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    else
      for index = 1, #self.TutorialStepList do
        local curWidget = self.WidgetBP.UniFallView_Skills:GetEntryWidgetFromItem(index - 1)
        if curWidget then
          local TutorialStep = self.TutorialStepList[index]
          local StepConfig = TutorialStep.Data.TutorialStepConfig
          curWidget.Key_InputPrompt:NativeSetText(self:MatchActionImg(StaticLogicKey2InputActionMap[StepConfig.CommandIcon]))
          curWidget.Key_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
      end
    end
  end
end

function c_UMG_CharacterTutorial_SkillsList:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget.UMG_Skills_Button[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterTutorial_SkillsList:MatchActionImg(actionName)
  if not self.GameSettingSubModule then
    return ""
  end
  local keyName = self.GameSettingSubModule:GetPlayerMappingCurrentKey(actionName)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

function c_UMG_CharacterTutorial_SkillsList:MatchSkillIcon(SkillName)
  if not SkillName or 0 == SkillName then
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Attack01.icon_Skill_Munin_Attack01"
  end
  local commonIconPath = self.ParentSubModule.SubModuleConfig.CommonIconPath
  if commonIconPath[SkillName] then
    return commonIconPath[SkillName]
  end
  local CharacterName = self.UISystem.CharacterName
  if not CharacterName then
    _SP.Logger.Log("c_UMG_CharacterTutorial_SkillsList: MatchSkillIcon CharacterName is nil")
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Attack01.icon_Skill_Munin_Attack01"
  end
  return table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    CharacterName,
    "/icon_Skill_",
    CharacterName,
    "_",
    SkillName,
    ".icon_Skill_",
    CharacterName,
    "_",
    SkillName
  })
end

function c_UMG_CharacterTutorial_SkillsList:OnInputStateChanged(PreInputType, CurInputType)
  self.CurInputType = CurInputType
  if CurInputType == _SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuide then
    self:SetWidgetLuaBindingValue("CanvasPanel_Root_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("CanvasPanel_Root_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

return c_UMG_CharacterTutorial_SkillsList
