local s_CSM_DUID_DungeonRedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DUID_DungeonRedDot:OnConstruct(waitingList)
end

function s_CSM_DUID_DungeonRedDot:OnInitialize(waitingList)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self:BuildAllVisibleRedDotChains()
end

function s_CSM_DUID_DungeonRedDot:OnUnInitialize()
  self:ClearAllRedDotChains()
  self.RedDotUIModule = nil
end

function s_CSM_DUID_DungeonRedDot:BuildAllVisibleRedDotChains()
  if not self.RedDotUIModule then
    return
  end
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  if not TabTable then
    return
  end
  for TabID, TabConfig in pairs(TabTable) do
    self:TryBuildRedDotChain_DungeonTab(TabID, TabConfig.bHidden)
  end
end

function s_CSM_DUID_DungeonRedDot:ClearAllRedDotChains()
  if not self.RedDotUIModule then
    return
  end
  self.RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonTab)
end

function s_CSM_DUID_DungeonRedDot:TryBuildRedDotChain_DungeonTab(InDungeonTabID, InIsHidden)
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] s_CSM_DUID_DungeonRedDot:TryBuildRedDotChain_DungeonTab - RedDotUIModule not found")
    return
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] s_CSM_DUID_DungeonRedDot:TryBuildRedDotChain_DungeonTab - GlobalEvent not found")
    return
  end
  local DungeonTabConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable, InDungeonTabID)
  if not DungeonTabConfigRow then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsTabTable", InDungeonTabID, nil, "[DungeonUIDispatcher] s_CSM_DUID_DungeonRedDot:TryBuildRedDotChain_DungeonTab - not found DungeonTabConfig,InDungeonTabID is %s", tostring(InDungeonTabID))
    return
  end
  for _, DungeonGroupID in pairs(DungeonTabConfigRow.ListID) do
    if InIsHidden then
      self.RedDotUIModule:DisableRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, DungeonGroupID)
    else
      local DungeonTypeInstConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonTabConfigRow.DungeonTypeInst)
      if DungeonTypeInstConfig then
        local DynamicInfo_Unlock = {
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonTab,
            DynamicId = InDungeonTabID
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock,
            DynamicId = DungeonGroupID
          }
        }
        self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfo_Unlock)
        local bUnlocked = not DungeonTypeInstConfig.UnlockCondition or GlobalEventModule:IsUnlockConditionReached(DungeonTypeInstConfig.UnlockCondition)
        if not bUnlocked then
          self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonTab, InDungeonTabID, false, "DungeonType not unlocked")
        end
      end
    end
  end
end

return s_CSM_DUID_DungeonRedDot
