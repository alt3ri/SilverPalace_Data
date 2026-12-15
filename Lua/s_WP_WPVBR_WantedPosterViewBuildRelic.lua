local s_WP_WPVBR_WantedPosterViewBuildRelic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnConstruct(waitingList)
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnInitialize(waitingList)
  self.RelicDataSubModule = self:GetOtherSubModule("Relic")
  self.WidgetName = nil
  self.RelicUISystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBuildRelic)
  if nil ~= self.RelicUISystemHandle then
    self.RelicUISystemHandle:RegisterOnSystemFunctionActive(self, self.OnBlessingViewBuildRelicActive)
    self.RelicUISystemHandle:RegisterOnSystemFunctionDeActive(self, self.OnBlessingViewBuildRelicDeActive)
  end
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnInitializeNetworkData(waitingList)
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnActive()
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnClear(waitingList)
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnUnInitialize()
  if self.RelicUISystemHandle ~= nil then
    self.RelicUISystemHandle:UnRegisterOnSystemFunctionActive()
    self.RelicUISystemHandle:UnRegisterOnSystemFunctionDeActive()
    self.RelicUISystemHandle = nil
  end
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnBlessingViewBuildRelicActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if SwitcherParams then
    self.WidgetName = SwitcherParams.WidgetName
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:OnBlessingViewBuildRelicDeActive(Params)
  if self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:GetPlayerRelicIDList()
  local PlayerRelicInfo = {}
  if self.RelicDataSubModule then
    PlayerRelicInfo = self.RelicDataSubModule:GetRelicList()
  end
  table.sort(PlayerRelicInfo, function(a, b)
    local QualityA = a.Quality
    local QualityB = b.Quality
    if QualityA ~= QualityB then
      return QualityA > QualityB
    end
    return a.RelicID < b.RelicID
  end)
  return PlayerRelicInfo
end

function s_WP_WPVBR_WantedPosterViewBuildRelic:GetRelicInfo(RelicID)
  local RelicInfo = {}
  local C_RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, RelicID)
  if C_RelicConfig then
    RelicInfo.NameID = C_RelicConfig.Name
    RelicInfo.IconPath = C_RelicConfig.IconPath
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(C_RelicConfig.Desc)
    local DescValue = C_RelicConfig.DescValue
    if DescValue and #DescValue > 0 then
      DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValue))
    end
    RelicInfo.DescText = DescText
  else
    return RelicInfo, false
  end
  local P_RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, RelicID)
  if P_RelicConfig then
    RelicInfo.Quality = P_RelicConfig.Quality
  else
    return RelicInfo, false
  end
  return RelicInfo, true
end

return s_WP_WPVBR_WantedPosterViewBuildRelic
