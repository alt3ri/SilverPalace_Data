local c_UMG_MiddleUpPop_WorldLevelUp = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")

function c_UMG_MiddleUpPop_WorldLevelUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LevelStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LevelSingleNumVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UPTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PrevPlayerLevelMax = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrPlayerLevelMax = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LevelMaxUpText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.middlePopSys = self.ParentSubModule:GetSubModuleSystem("MiddleUpPop")
  self:SetWidgetLuaBindingValue("UPTitleText", _SP.MultiLanguageManager:GetLanguageTransData(1019900041))
  self:SetWidgetLuaBindingLocalizedText("LevelMaxUpText", 1900999044)
  self.P_WorldLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldLevelTable)
end

function c_UMG_MiddleUpPop_WorldLevelUp:OnUnInitialize()
end

function c_UMG_MiddleUpPop_WorldLevelUp:OnShow()
  self.playOutAnimationEvent = self.middlePopSys.OnWorldLevelLoopEvent:Register(self, self.PlayAnimationOut)
  self.WidgetBP.NiagaraSystemWidget_LevelUp:ActivateSystem(true)
  self:StopAllUserWidgetAnimationEvent()
  self:PlayAnimation_ReceiveEndByTimer("WorldLevelUp_In")
  self.CurrentAnimationName = "WorldLevelUp_In"
  self.AnimationPlaying = true
  _SP.AudioUtil.PlayAudioAt2DSync(14041)
end

function c_UMG_MiddleUpPop_WorldLevelUp:OnHidden()
  self.middlePopSys.OnWorldLevelLoopEvent:UnRegister(self.playOutAnimationEvent)
  self.WidgetBP.NiagaraSystemWidget_LevelUp:DeactivateSystem()
end

function c_UMG_MiddleUpPop_WorldLevelUp:InitData(showData)
  local LevelInt = tonumber(showData[2]) or 0
  local LevelStr = tostring(LevelInt)
  self:SetWidgetLuaBindingValue("LevelStr", LevelStr)
  if LevelInt < 10 then
    if self.ViewModel.LevelSingleNumVisi ~= UE.ESlateVisibility.Collapsed then
      self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.Collapsed)
    end
  elseif self.ViewModel.LevelSingleNumVisi ~= UE.ESlateVisibility.SelfHitTestInvisible then
    self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:ShowPlayerLevelMax(LevelInt)
end

function c_UMG_MiddleUpPop_WorldLevelUp:WorldLevelUp_In_OnAnimationEnd()
  if self.middlePopSys then
    self.middlePopSys:StartLoopAnim(self.WidgetBP.LoopTime)
  end
end

function c_UMG_MiddleUpPop_WorldLevelUp:PlayAnimationOut()
  self:PlayAnimation_ReceiveEndByTimer("WorldLevelUp_Out")
  self.CurrentAnimationName = "WorldLevelUp_Out"
end

function c_UMG_MiddleUpPop_WorldLevelUp:WorldLevelUp_Out_OnAnimationEnd()
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_MiddleUpPop_WorldLevelUp:ShowPlayerLevelMax(CurrWorldLevel)
  local PrevWorldLevel = CurrWorldLevel - 1
  local PrevWorldLevelData, CurrWorldLevelData
  for _, WorldLevelData in pairs(self.P_WorldLevelTable) do
    if WorldLevelData.ID == PrevWorldLevel then
      PrevWorldLevelData = WorldLevelData
    end
    if WorldLevelData.ID == CurrWorldLevel then
      CurrWorldLevelData = WorldLevelData
    end
  end
  local CurrLevelMaxVisibility = _SP.SPUtil.CountTableNum(PrevWorldLevelData) <= 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local FullLevelMaxVisibility = _SP.SPUtil.CountTableNum(CurrWorldLevelData) <= 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local LevelMaxUpTextVisibility = (_SP.SPUtil.CountTableNum(CurrWorldLevelData) > 0 or _SP.SPUtil.CountTableNum(PrevWorldLevelData) > 0) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.icon_LeveUp:SetVisibility(CurrLevelMaxVisibility)
  self.WidgetBP.SPTextBlock_Leveup:SetVisibility(CurrLevelMaxVisibility)
  self.WidgetBP.HorizontalBox_Breakthrough:SetVisibility(FullLevelMaxVisibility)
  self.WidgetBP.SPTextBlock_LevelMaxUpText:SetVisibility(LevelMaxUpTextVisibility)
  if PrevWorldLevelData then
    self:SetWidgetLuaBindingValue("PrevPlayerLevelMax", PrevWorldLevelData.max_team_level)
  end
  if CurrWorldLevelData then
    self:SetWidgetLuaBindingValue("CurrPlayerLevelMax", CurrWorldLevelData.max_team_level)
  end
end

return c_UMG_MiddleUpPop_WorldLevelUp
