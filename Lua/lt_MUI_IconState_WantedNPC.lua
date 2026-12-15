local lt_MUI_IconState_WantedNPC = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_WantedNPC:InitState()
  self.WantedMap = _SP.ModuleManager.CurrentModule:GetSubModule("WantedMap")
  if not self.WantedMap then
    _SP.Logger:LogError("WantedMap is nil")
    return
  end
  self.WantedPosterMapUI = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterMapUI")
  if not self.WantedPosterMapUI then
    _SP.Logger:LogError("WantedPosterMapUI is nil")
    return
  end
  self.Bind_WantedNPCStateChange = self.WantedMap:RegisterEventStatusUpdateDelegate(self, self.OnWantedNPCStateChange)
  self.EventType = self.WantedPosterMapUI:GetEventType(self.IconObject.TagInfoWrap.TagInfo.TagID)
  local EventIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterMapEventIcon, self.EventType)
  if EventIconConfig then
    self.NormalIconID = EventIconConfig.Normal_IconID
    self.Grey_IconID = EventIconConfig.Grey_IconID
  end
  self:OnWantedNPCStateChange()
end

function lt_MUI_IconState_WantedNPC:OnWantedNPCStateChange()
  local EventID = self.IconObject.TagInfoWrap.TagInfo.TagID
  local EventStatus = self.WantedMap:GetEventStatus(EventID)
  if EventStatus == self.WantedMap.SubModuleConfig.WantedStepStatus.ENM_AWARD_FINISHED then
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, self.Grey_IconID)
    self.IconPath = IconCfg.IconPath
    self.TopIconPath = IconCfg.TopIconPath
    self:LoadIcon(self.Widget.MiniMap_Icon, self.IconPath)
    self:LoadIcon(self.Widget.Img_TextBg, self.GreyBgPath)
    self.Widget.Img_TextBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Img_TextBg_CanReceive:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Img_Icon_Completed:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Img_Completed_Tab:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, self.NormalIconID)
    self.IconPath = IconCfg.IconPath
    self.TopIconPath = IconCfg.TopIconPath
    self:LoadIcon(self.Widget.MiniMap_Icon, self.IconPath)
    self:LoadIcon(self.Widget.Img_TextBg, self.NormalBgPath)
    self.Widget.Img_TextBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Img_TextBg_CanReceive:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Img_Icon_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Img_Completed_Tab:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_MUI_IconState_WantedNPC:OnDestroy()
  if self.WantedMap then
    self.WantedMap:UnRegisterEventStatusUpdateDelegate(self.Bind_WantedNPCStateChange)
  end
end

return lt_MUI_IconState_WantedNPC
