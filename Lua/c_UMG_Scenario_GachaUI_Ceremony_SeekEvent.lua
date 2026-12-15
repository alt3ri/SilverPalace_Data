local c_UMG_Scenario_GachaUI_Ceremony_SeekEvent = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IsOpen = false
end

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnUnInitialize")
  self.IsOpen = false
end

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnShow")
end

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnHidden")
end

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IsOpen = true
    if OpenData then
      local PrepareSeekNodeIDs = {}
      if OpenData.PrepareSeekShootNodeID and OpenData.PrepareSeekShootNodeID ~= "" then
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget - PrepareSeekShootNodeID is %s", tostring(OpenData.PrepareSeekShootNodeID))
        table.insert(PrepareSeekNodeIDs, tonumber(OpenData.PrepareSeekShootNodeID))
      end
      if OpenData.PrepareSeekTimeOutNodeID and "" ~= OpenData.PrepareSeekTimeOutNodeID then
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget - PrepareSeekTimeOutNodeID is %s", tostring(OpenData.PrepareSeekTimeOutNodeID))
        table.insert(PrepareSeekNodeIDs, tonumber(OpenData.PrepareSeekTimeOutNodeID))
      end
      if OpenData.PrepareSeekTurnNodeID and "" ~= OpenData.PrepareSeekTurnNodeID then
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget - PrepareSeekTurnNodeID is %s", tostring(OpenData.PrepareSeekTurnNodeID))
        table.insert(PrepareSeekNodeIDs, tonumber(OpenData.PrepareSeekTurnNodeID))
      end
      if #PrepareSeekNodeIDs > 0 then
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:OnOpenScenarioWidget - OnQTEPrepareSeekNodeOpenedEvent")
        self.ParentSubModule.SubSystems.ScenarioUISys.OnQTEPrepareSeekNodeOpenedEvent:Broadcast(PrepareSeekNodeIDs)
      end
    end
  end
end

function c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony_SeekEvent:CloseScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IsOpen = false
  end
end

return c_UMG_Scenario_GachaUI_Ceremony_SeekEvent
