local lt_MUI_IconState_CollectionRegion = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_IconState_CollectionRegion:InitState()
  self:SetAndLoadIcon(self.IconObject:GetIconImage())
  self:RefreshNum()
  self:RegisterNumChangeListener()
end

function lt_MUI_IconState_CollectionRegion:RefreshNum()
  local Widget = self.Widget
  if not Widget or not Widget.Txt_Num then
    return
  end
  local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    return
  end
  local Num = CollectionObjectModule:GetEnrichmentAreaNum(self.TagInfo.TagID) or 0
  if Num > 0 and Widget.Panel_Num then
    SPUILib.SetWidgetVisibility(Widget.Panel_Num, UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Txt_Num:SetText(tostring(Num))
  elseif Widget.Panel_Num then
    SPUILib.SetWidgetVisibility(Widget.Panel_Num, UE.ESlateVisibility.Collapsed)
  end
end

function lt_MUI_IconState_CollectionRegion:RegisterNumChangeListener()
  local Widget = self.Widget
  if not Widget or not Widget.Txt_Num then
    return
  end
  local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    return
  end
  self.NumChangeBindID = CollectionObjectModule:RegisterOnEnrichmentAreaNumChangedDelegate(self, self.OnEnrichmentAreaNumChanged)
end

function lt_MUI_IconState_CollectionRegion:OnEnrichmentAreaNumChanged(EnrichmentAreaID)
  if EnrichmentAreaID ~= self.TagInfo.TagID then
    return
  end
  self:RefreshNum()
end

function lt_MUI_IconState_CollectionRegion:OnDestroy()
  if self.NumChangeBindID then
    local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
    if CollectionObjectModule then
      CollectionObjectModule:UnRegisterOnEnrichmentAreaNumChangedDelegate(self.NumChangeBindID)
    end
    self.NumChangeBindID = nil
  end
end

return lt_MUI_IconState_CollectionRegion
