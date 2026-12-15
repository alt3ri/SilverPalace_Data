local c_UMG_UrbanMemoryUI_Observe = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_UrbanMemoryUI_Observe:OnInitialize()
  self.UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not self.UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Observe:OnUpdate UrbanMemoryModule is nil")
    return
  end
  self:OnUpdate()
end

function c_UMG_UrbanMemoryUI_Observe:OnUnInitialize()
  self.UrbanMemoryModule = nil
end

function c_UMG_UrbanMemoryUI_Observe:OnUpdate()
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Observe:OnUpdate WidgetBP is nil")
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Observe:OnUpdate FunctionalNPCModule is nil")
    return
  end
  local Config = FunctionalNPCModule:GetFunctionalNpcTemplateDataByWidgetCompID(self.SceneWidgetComponentID)
  if not Config then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Observe:OnUpdate Config is nil")
    return
  end
  local State = self.UrbanMemoryModule:GetObserveCollectionStateByID(Config.ID)
  local IconState = self:GetIconState(Config.ID, State)
  if IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Not then
    self.WidgetBP.Overlay_Not:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Overlay_Reach:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach then
    self.WidgetBP.Overlay_Not:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Reach:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Overlay_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete then
    self.WidgetBP.Overlay_Not:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Reach:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Complete:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Overlay_Not:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Reach:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_UrbanMemoryUI_Observe:GetIconState(observe_id, observe_state)
  local ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable, observe_id)
  local ObserveCollectionType = ObserveCollection.ObserveCollectionType
  if ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.WithoutCondition then
    if observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    else
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    end
  elseif ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Invisible then
    if observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    elseif observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    else
      return nil
    end
  elseif ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Tag then
    if observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Not
    elseif observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Not
    elseif observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    elseif observe_state == self.UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    end
  end
end

return c_UMG_UrbanMemoryUI_Observe
