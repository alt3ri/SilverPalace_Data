local c_UMG_Scenario_MultiText = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_MultiText:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnInitialize")
  self.MultiTextDefaultStayTime = 2
  self.MultiTextTimerHandle = nil
  self.MultiTextItems = nil
  self.CurrentMultiTextIndex = 0
  self.bIsClosing = false
  self.bHasRequestedExit = false
end

function c_UMG_Scenario_MultiText:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnUnInitialize")
  self:CloseScenarioWidget()
  self.MultiTextItems = nil
  self.CurrentMultiTextIndex = 0
  self.OpenData = nil
end

function c_UMG_Scenario_MultiText:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnShow")
end

function c_UMG_Scenario_MultiText:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnHidden")
end

function c_UMG_Scenario_MultiText:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnOpenScenarioWidget")
  self.OpenData = OpenData
  self.bIsClosing = false
  self.bHasRequestedExit = false
  self.CurrentMultiTextIndex = 0
  self:ClearMultiTextTimer()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:OnOpenScenarioWidget WidgetBP is invalid")
    return false
  end
  self:ParseMultiTextItems(OpenData)
  if not self.MultiTextItems or #self.MultiTextItems <= 0 then
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:OnOpenScenarioWidget MultiTextItems is empty")
    return false
  end
  self.FadeType = tonumber(OpenData and OpenData.FadeType) or 1
  _SP.Logger.Log(string.format("c_UMG_Scenario_MultiText:OnOpenScenarioWidget count=%d fadeType=%d", #self.MultiTextItems, self.FadeType))
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  return self:PlayMultiTextByIndex(1)
end

function c_UMG_Scenario_MultiText:ParseMultiTextItems(OpenData)
  self.MultiTextItems = {}
  if not OpenData then
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:ParseMultiTextItems OpenData is nil")
    return
  end
  local RawTextIDList = OpenData.MultiTextIDList or ""
  if "" == RawTextIDList then
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:ParseMultiTextItems MultiTextIDList is empty")
    return
  end
  local RawTextIDArray = _SP.SPUtil.split(RawTextIDList, "#")
  local RawTextTimeArray = {}
  if OpenData.MultiTextTimeList and "" ~= OpenData.MultiTextTimeList then
    RawTextTimeArray = _SP.SPUtil.split(OpenData.MultiTextTimeList, "#")
  end
  for Index = 1, #RawTextIDArray do
    local TextID = tonumber(RawTextIDArray[Index])
    if TextID and TextID > 0 then
      local StayTime = tonumber(RawTextTimeArray[Index]) or self.MultiTextDefaultStayTime
      if StayTime <= 0 then
        StayTime = self.MultiTextDefaultStayTime
      end
      self.MultiTextItems[#self.MultiTextItems + 1] = {TextID = TextID, StayTime = StayTime}
    else
      _SP.Logger.LogWarn(string.format("c_UMG_Scenario_MultiText:ParseMultiTextItems ignore invalid text id at index %d value=%s", Index, tostring(RawTextIDArray[Index])))
    end
  end
end

function c_UMG_Scenario_MultiText:PlayMultiTextByIndex(Index)
  _SP.Logger.Log(string.format("c_UMG_Scenario_MultiText:PlayMultiTextByIndex index=%d", Index))
  if self.bIsClosing or self.bHasRequestedExit then
    return false
  end
  local TextInfo = self.MultiTextItems and self.MultiTextItems[Index]
  if not TextInfo then
    _SP.Logger.Log("c_UMG_Scenario_MultiText:PlayMultiTextByIndex no more text, request exit")
    self:TryExitGameSystem()
    return false
  end
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:PlayMultiTextByIndex WidgetBP is invalid")
    self:TryExitGameSystem()
    return false
  end
  self.CurrentMultiTextIndex = Index
  local ScenarioLocalizedText_1 = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(TextInfo.TextID))
  self.WidgetBP.TextDesc:SetText(ScenarioLocalizedText_1)
  self:StartMultiTextTimer(TextInfo.StayTime)
  return true
end

function c_UMG_Scenario_MultiText:StartMultiTextTimer(StayTime)
  local RealStayTime = tonumber(StayTime) or self.MultiTextDefaultStayTime
  if RealStayTime <= 0 then
    RealStayTime = self.MultiTextDefaultStayTime
  end
  _SP.Logger.Log(string.format("c_UMG_Scenario_MultiText:StartMultiTextTimer stayTime=%.2f index=%d", RealStayTime, self.CurrentMultiTextIndex))
  self:ClearMultiTextTimer()
  if self.ViewModel then
    self.MultiTextTimerHandle = self.ViewModel:StartTimer_Callback(RealStayTime, self, self.OnMultiTextStayTimeEnd, {})
  else
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:StartMultiTextTimer ViewModel is nil")
  end
end

function c_UMG_Scenario_MultiText:ClearMultiTextTimer()
  if self.MultiTextTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.MultiTextTimerHandle)
  end
  self.MultiTextTimerHandle = nil
end

function c_UMG_Scenario_MultiText:OnMultiTextStayTimeEnd()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:OnMultiTextStayTimeEnd")
  self.MultiTextTimerHandle = nil
  if self.bIsClosing or self.bHasRequestedExit then
    return
  end
  self:PlayMultiTextByIndex((self.CurrentMultiTextIndex or 0) + 1)
end

function c_UMG_Scenario_MultiText:TryExitGameSystem()
  if self.bHasRequestedExit then
    return
  end
  self.bHasRequestedExit = true
  _SP.Logger.Log("c_UMG_Scenario_MultiText:TryExitGameSystem")
  local MultiTextStorySystem = self.ParentSubModule:GetSubModuleSystem("MultiTextStory")
  if MultiTextStorySystem and MultiTextStorySystem.TryExitGameSystem then
    return MultiTextStorySystem:TryExitGameSystem()
  else
    _SP.Logger.LogError("c_UMG_Scenario_MultiText:TryExitGameSystem MultiTextStorySystem is nil or TryExitGameSystem is missing")
  end
end

function c_UMG_Scenario_MultiText:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_MultiText:CloseScenarioWidget")
  self.bIsClosing = true
  self.bHasRequestedExit = true
  self:ClearMultiTextTimer()
  self.MultiTextItems = nil
  self.CurrentMultiTextIndex = 0
  self.OpenData = nil
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_MultiText:CloseScenarioWidget WidgetBP is invalid, return")
    return
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.Logger.Log("c_UMG_Scenario_MultiText:CloseScenarioWidget WidgetBP:SetVisibility Collapsed")
end

return c_UMG_Scenario_MultiText
