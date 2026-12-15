local s_CSM_GCLUI_GuideCheckListUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GCLUI_GuideCheckListUI:OnConstruct(waitingList)
end

function s_CSM_GCLUI_GuideCheckListUI:OnInitialize(waitingList)
  self.GuideList_Lua = self.ViewModel:GetWidgetLuaObject("UMG_GuideList")
  self.GuideCheckListSubModule = self:GetOtherSubModule("GuideCheckList")
  if not self.GuideCheckListSubModule then
    _SP.Logger.LogError("s_CSM_GCLUI_GuideCheckListUISystem : GuideCheckListSubModule is nil")
    return
  end
  self.GuideCheckListStartHandle = self.GuideCheckListSubModule:RegisterGuideStartDelegate(self, self.OnGuideCheckListStart)
end

function s_CSM_GCLUI_GuideCheckListUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GCLUI_GuideCheckListUI:OnActive()
end

function s_CSM_GCLUI_GuideCheckListUI:OnClear(waitingList)
end

function s_CSM_GCLUI_GuideCheckListUI:OnUnInitialize()
  if self.GuideCheckListStartHandle then
    self.GuideCheckListSubModule:UnRegisterGuideStartDelegate(self.GuideCheckListStartHandle)
  end
end

function s_CSM_GCLUI_GuideCheckListUI:OnGuideCheckListStart(GuideID)
  self.GuideList_Lua:OpenGuideList(GuideID)
end

function s_CSM_GCLUI_GuideCheckListUI:OnCurrentListAnimationEnd(GroupID)
  self.GuideCheckListSubModule:OnCurrentListAnimationEnd(GroupID)
end

function s_CSM_GCLUI_GuideCheckListUI:GetCheckListGuideInfo(GuideID)
  local GuideInfo = {}
  local SortedGroupIDs = {}
  local GuideConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CheckListGourpGuideTable, GuideID)
  if GuideConfig then
    local Items = GuideConfig.Items
    GuideInfo.Title = GuideConfig.Title
    GuideInfo.IconPath = GuideConfig.IconPath
    GuideInfo.SubGuideInfoList = {}
    for Index, SubGuideID in ipairs(Items) do
      local SubGuideConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CheckListItemGuideTable, tonumber(SubGuideID))
      if SubGuideConfig then
        local GroupID = SubGuideConfig.GroupID
        if not GuideInfo.SubGuideInfoList[GroupID] then
          GuideInfo.SubGuideInfoList[GroupID] = {}
        end
        local SubGuideInfo = {}
        SubGuideInfo.SubGuideID = SubGuideConfig.ID
        SubGuideInfo.Content = SubGuideConfig.Content
        SubGuideInfo.FinishTimes = SubGuideConfig.FinishTimes
        table.insert(GuideInfo.SubGuideInfoList[GroupID], SubGuideInfo)
      else
        _SP.Logger.LogWarn("Can not find DataTable SubGuideID:" .. tostring(SubGuideID) .. "  in C_CheckListItemGuideTable")
      end
    end
    for key, _ in pairs(GuideInfo.SubGuideInfoList) do
      table.insert(SortedGroupIDs, key)
    end
    table.sort(SortedGroupIDs)
  else
    _SP.Logger.LogWarn("Can not find DataTable GuideID:" .. tostring(GuideID) .. "  in C_CheckListGourpGuideTable")
  end
  return GuideInfo, SortedGroupIDs
end

return s_CSM_GCLUI_GuideCheckListUI
