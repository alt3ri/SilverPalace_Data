local c_UMG_MiddleUpPop_AdventureLevelUp = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")

function c_UMG_MiddleUpPop_AdventureLevelUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LevelStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurLevelExpPercentStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LevelSingleNumVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LevelTypeSwit = _SP.CommonDefine.WidgetLuaBindingType.int32,
    LevelUpTitleVIsi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UPTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExpMax = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExpTitle = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PercentMat1 = self.WidgetBP.Image_Progress:GetDynamicMaterial()
  self.PercentMat2 = self.WidgetBP.Image_Progress_Max:GetDynamicMaterial()
  self.PercentMatTwoColor = self.PercentMat2:K2_GetVectorParameterValue("MaskProcess")
  self:SetWidgetLuaBindingValue("UPTitleText", _SP.MultiLanguageManager:GetLanguageTransData(1019900038))
  self:SetWidgetLuaBindingValue("ExpMax", _SP.MultiLanguageManager:GetLanguageTransData(1019900040))
  self.AnimState = {
    FirstPercentUpTime = {
      1,
      self.WidgetBP.FirstPercentUpTime
    },
    FirstWaitingTime = {
      2,
      self.WidgetBP.FirstWaitingTime
    },
    SecondPercentUpTime = {
      3,
      self.WidgetBP.SecondPercentUpTime
    },
    SecondWaitingTime = {
      4,
      self.WidgetBP.SecondWaitingTime
    }
  }
end

function c_UMG_MiddleUpPop_AdventureLevelUp:OnUnInitialize()
  self.PercentMat1 = nil
  self.PercentMat2 = nil
end

function c_UMG_MiddleUpPop_AdventureLevelUp:OnShow()
  self.WidgetBP.NiagaraSystemWidget_Disappear:ActivateSystem(true)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTimeTick)
  _SP.AudioUtil.PlayAudioAt2DSync(14064)
  self:StopAllUserWidgetAnimationEvent()
  self:SetAnimationState(self.AnimState.FirstPercentUpTime)
  self.LevelTypeSwitTemp = 0
end

function c_UMG_MiddleUpPop_AdventureLevelUp:OnTimeTick(DeltaTime)
  if self.AnimTimer and not self.AnimTimer.bPause then
    self.AnimTimer:TickEvent(DeltaTime)
    if self.CurExpPercent < self.TargetExpPercent then
      local CurExpPercent = self.CurExpPercent + self.CurAnimStateSpeed * DeltaTime
      if CurExpPercent < self.TargetExpPercent then
        self.CurExpPercent = CurExpPercent
      else
        self.CurExpPercent = self.TargetExpPercent
      end
      self:UpdateExpPercent(self.CurExpPercent)
    end
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimTimer then
    self.AnimTimer = nil
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:InitData(showData)
  if showData then
    self.CurLevelInt = tonumber(showData[1]) or 0
    self.TargetLevelInt = tonumber(showData[2]) or 0
    self.CurExpInt = tonumber(showData[3]) or 0
    self.TargetExpInt = tonumber(showData[4]) or 0
  end
  _SP.Logger.Log(string.format("c_UMG_MiddleUpPop_AdventureLevelUp:InitData  CurLevelInt:%d   TargetLevelInt:%d   CurExpInt:%d    TargetExpInt:%d", self.CurLevelInt, self.TargetLevelInt, self.CurExpInt, self.TargetExpInt))
  if self.CurLevelInt == self.TargetLevelInt then
    if self.ViewModel.LevelUpTitleVIsi ~= UE.ESlateVisibility.Collapsed then
      self:SetWidgetLuaBindingValue("LevelUpTitleVIsi", UE.ESlateVisibility.Collapsed)
    end
  elseif self.ViewModel.LevelUpTitleVIsi ~= UE.ESlateVisibility.SelfHitTestInvisible then
    self:SetWidgetLuaBindingValue("LevelUpTitleVIsi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local LevelStr = tostring(self.CurLevelInt)
  self:SetWidgetLuaBindingValue("LevelStr", LevelStr)
  if self.TargetLevelInt < 10 then
    if self.ViewModel.LevelSingleNumVisi ~= UE.ESlateVisibility.Collapsed then
      self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.Collapsed)
    end
  elseif self.ViewModel.LevelSingleNumVisi ~= UE.ESlateVisibility.SelfHitTestInvisible then
    self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local ExpIncrement = 0
  for Level = self.CurLevelInt, self.TargetLevelInt - 1 do
    local ExpMaxTemp = self:GetExpMaxByLevel(Level) or 0
    ExpIncrement = ExpIncrement + ExpMaxTemp
  end
  self:SetCurLevelInfo(self.CurLevelInt)
  ExpIncrement = ExpIncrement - self.CurExpInt + self.TargetExpInt
  local ExpIncrementStr = _SP.MultiLanguageManager:GetLanguageTransData(1019900039)
  local ExpIncrementStrNum = tostring(ExpIncrement)
  ExpIncrementStr = UE.USPFunctionLibrary.FormatText_CPP(ExpIncrementStr, ExpIncrementStrNum)
  self:SetWidgetLuaBindingValue("ExpTitle", ExpIncrementStr)
  if self.CurLevelExpMax and self.CurExpInt > self.CurLevelExpMax then
    self.CurExpInt = self.CurLevelExpMax
  end
  local CurExpPercent = self:GetExpPercent(self.CurLevelInt)
  self:UpdateExpPercent(CurExpPercent)
  if self.CurLevelExpMaxStr then
    self:SetWidgetLuaBindingValue("CurLevelExpPercentStr", tostring(self.CurExpInt) .. "/" .. self.CurLevelExpMaxStr)
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:SetAnimationState(AnimStateType)
  self.CurAnimState = AnimStateType
  if self.AnimTimer then
    self.AnimTimer:Pause()
  else
    self.AnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  end
  local IsWaitingTime = false
  if AnimStateType == self.AnimState.FirstPercentUpTime then
    self:PlayAnimation_ReceiveEndByTimer("AdventureLevelUp_In")
    self.CurrentAnimationName = "AdventureLevelUp_In"
    self.AnimationPlaying = true
    self.AnimTimer:Bind(self, self.EndFirstHalfTimeEvent)
  elseif AnimStateType == self.AnimState.FirstWaitingTime then
    self.AnimTimer:Bind(self, self.EndFirstWaitingTimeEvent)
    IsWaitingTime = true
  elseif AnimStateType == self.AnimState.SecondPercentUpTime then
    self.AnimTimer:Bind(self, self.EndSecondPercentUpTimeEvent)
  elseif AnimStateType == self.AnimState.SecondWaitingTime then
    self.AnimTimer:Bind(self, self.EndSecondWaitingTimeEvent)
    IsWaitingTime = true
  else
    return
  end
  if IsWaitingTime then
    self.CurAnimStateSpeed = 0
  else
    local CurLvTargetExp = self.TargetExpInt
    if self.CurLevelInt < self.TargetLevelInt then
      CurLvTargetExp = self.CurLevelExpMax
    elseif CurLvTargetExp > self.CurLevelExpMax then
      CurLvTargetExp = self.CurLevelExpMax
    end
    self.CurExpPercent = self.CurExpInt / self.CurLevelExpMax
    self.TargetExpPercent = CurLvTargetExp / self.CurLevelExpMax
    self.CurAnimStateSpeed = (self.TargetExpPercent - self.CurExpPercent) / self.CurAnimState[2]
  end
  self.AnimTimer:Start(false, self.CurAnimState[2])
end

function c_UMG_MiddleUpPop_AdventureLevelUp:EndFirstHalfTimeEvent()
  if self.CurAnimState == self.AnimState.FirstPercentUpTime and self.AnimTimer then
    self.AnimTimer:Pause()
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:EndFirstWaitingTimeEvent()
  if self.CurAnimState == self.AnimState.FirstWaitingTime and self.AnimTimer then
    self.AnimTimer = nil
    self.WidgetBP.NiagaraSystemWidget_Disappear:DeactivateSystem()
    self.WidgetBP.NiagaraSystemWidget_Appear:ActivateSystem(true)
    self:PlayAnimation_ReceiveEndByTimer("AdventureLevelUp_Out")
    self.CurrentAnimationName = "AdventureLevelUp_Out"
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:EndSecondPercentUpTimeEvent()
  if self.CurAnimState == self.AnimState.SecondPercentUpTime and self.AnimTimer then
    self.AnimTimer = nil
    self.CurExpPercent = self.TargetExpPercent
    self:UpdateExpPercent(self.CurExpPercent)
    self:SetAnimationState(self.AnimState.SecondWaitingTime)
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:EndSecondWaitingTimeEvent()
  if self.CurAnimState == self.AnimState.SecondWaitingTime and self.AnimTimer then
    self.AnimTimer = nil
    self.WidgetBP.NiagaraSystemWidget_Disappear:DeactivateSystem()
    self.WidgetBP.NiagaraSystemWidget_Appear:ActivateSystem(true)
    self:PlayAnimation_ReceiveEndByTimer("AdventureLevelUp_Out")
    self.CurrentAnimationName = "AdventureLevelUp_Out"
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:GetExpPercent(ExpLevel)
  local ExpMaxVal = self:GetExpMaxByLevel(ExpLevel)
  if not ExpMaxVal then
    return 1
  else
    local CurLvTargetExp = self.TargetExpInt
    if self.CurLevelInt < self.TargetLevelInt then
      CurLvTargetExp = self.CurLevelExpMax
    elseif CurLvTargetExp > self.CurLevelExpMax then
      CurLvTargetExp = self.CurLevelExpMax
    end
    self.CurExpPercent = self.CurExpInt / self.CurLevelExpMax
    return self.CurExpPercent
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:GetExpMaxByLevel(ExpLevel)
  local TeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, ExpLevel)
  if TeamLevelInfo then
    return TeamLevelInfo.require_team_exp
  else
    _SP.Logger.LogCfgError("P_TeamLevelTable", ExpLevel, nil, "c_UMG_MiddleUpPop_AdventureLevelUp:GetExpMaxByLevel  TeamLevelTable cannot get Info By team_level:%s ", ExpLevel)
    return nil
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:IsMaxLevel(ExpLevel)
  local NextTeamLevel = ExpLevel + 1
  local NextTeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, NextTeamLevel)
  return nil == NextTeamLevelInfo
end

function c_UMG_MiddleUpPop_AdventureLevelUp:SetCurLevelInfo(LevelInt)
  self.CurLevelInt = LevelInt
  self.CurLevelExpMax = self:GetExpMaxByLevel(self.CurLevelInt)
  self.CurLevelExpMaxStr = tostring(self.CurLevelExpMax)
end

function c_UMG_MiddleUpPop_AdventureLevelUp:UpdateExpPercent(PercentVal)
  if self.PercentMat1 then
    self.PercentMat1:SetScalarParameterValue("Percent", PercentVal)
  end
  if self.PercentMat2 then
    self.PercentMatTwoColor.G = PercentVal
    self.PercentMat2:SetVectorParameterValue("MaskProcess", self.PercentMatTwoColor)
  end
  self:UpdateExpCountText(PercentVal)
end

function c_UMG_MiddleUpPop_AdventureLevelUp:UpdateExpCountText(PercentVal)
  if 1 == PercentVal then
    if 1 ~= self.LevelTypeSwitTemp then
      self.LevelTypeSwitTemp = 1
      local NewLevelExpPercentTab = {
        self.CurLevelExpMaxStr,
        "/",
        self.CurLevelExpMaxStr
      }
      local NewLevelExpPercentStr = table.concat(NewLevelExpPercentTab)
      self:SetWidgetLuaBindingValue("CurLevelExpPercentStr", NewLevelExpPercentStr)
    end
  else
    if 0 ~= self.LevelTypeSwitTemp then
      self.LevelTypeSwitTemp = 0
    end
    local CurLevelExp = PercentVal * self.CurLevelExpMax + 0.5
    CurLevelExp = math.floor(CurLevelExp)
    if self.CurExpInt == CurLevelExp then
      return
    else
      self.CurExpInt = CurLevelExp
    end
    local NewLevelExpPercentTab = {
      "0",
      "/",
      self.CurLevelExpMaxStr
    }
    NewLevelExpPercentTab[1] = tostring(self.CurExpInt)
    local NewLevelExpPercentStr = table.concat(NewLevelExpPercentTab)
    self:SetWidgetLuaBindingValue("CurLevelExpPercentStr", NewLevelExpPercentStr)
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:AdventureLevelUp_In_OnAnimationEnd()
  if self.CurLevelInt < self.TargetLevelInt then
    self:PlayAnimation_ReceiveEndByTimer("AdventureLevelUp_Event")
    self.CurrentAnimationName = "AdventureLevelUp_Event"
    _SP.AudioUtil.PlayAudioAt2DSync(14065)
    self.LevelTypeSwitTemp = 1
    local LevelStr = tostring(self.TargetLevelInt)
    self:SetWidgetLuaBindingValue("LevelStr", LevelStr)
    if self.TargetLevelInt < 10 then
      self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("LevelSingleNumVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self.CurExpPercent = self.TargetExpPercent
    self:UpdateExpPercent(self.CurExpPercent)
    self:SetAnimationState(self.AnimState.FirstWaitingTime)
  end
end

function c_UMG_MiddleUpPop_AdventureLevelUp:AdventureLevelUp_Event_OnAnimationEnd()
  if not self:IsMaxLevel(self.TargetLevelInt) or self.CurLevelExpMax < self.TargetExpInt then
    if self.TargetLevelInt > self.CurLevelInt then
      self:SetCurLevelInfo(self.TargetLevelInt)
      self.CurExpInt = 0
      self.CurExpPercent = 0
    end
    self.LevelTypeSwitTemp = 0
  end
  self.CurExpPercent = self.TargetExpPercent
  self:UpdateExpPercent(self.CurExpPercent)
  self:SetAnimationState(self.AnimState.SecondPercentUpTime)
end

function c_UMG_MiddleUpPop_AdventureLevelUp:AdventureLevelUp_Out_OnAnimationEnd()
  self.WidgetBP.NiagaraSystemWidget_Appear:DeactivateSystem()
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

return c_UMG_MiddleUpPop_AdventureLevelUp
