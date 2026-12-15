local s_BW_H_HouseUnlock = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseUnlock:OnConstruct()
  self.UnlockConditionTable = {}
  self:_initUnlockConditionTable()
end

function s_BW_H_HouseUnlock:OnInitialize()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    self.UnlockConditionChangeHandle = GlobalEventModule:RegisterUnlockConditionChange(self, self.OnUnlockConditionChange)
  end
end

function s_BW_H_HouseUnlock:OnUnInitialize()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    GlobalEventModule:UnregisterUnlockConditionChange(self.UnlockConditionChangeHandle)
  end
  self.UnlockConditionTable = nil
end

function s_BW_H_HouseUnlock:OnUnlockConditionChange(UnlockConditionID, bUnlocked)
  _SP.Logger.Log("==========s_BW_H_HouseUnlock:OnUnlockConditionChange, UnlockConditionID:" .. tostring(UnlockConditionID) .. ", bUnlocked:" .. tostring(bUnlocked))
  if not self.UnlockConditionTable then
    return
  end
  if not bUnlocked then
    return
  end
  local UnlockHouseId = self.UnlockConditionTable[UnlockConditionID]
  if not UnlockHouseId then
    return
  end
  _SP.Logger.Log(">>>>>>>>>s_BW_H_HouseUnlock:OnUnlockConditionChange: UnlockHouseId:" .. tostring(UnlockHouseId))
  local ParentSubModule = self.ParentSubModule
  ParentSubModule:Req_HouseUnlock(UnlockHouseId)
end

function s_BW_H_HouseUnlock:_initUnlockConditionTable()
  local HouseData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  for _, HouseInfo in pairs(HouseData) do
    local ConditionID = HouseInfo.ConditionID
    if ConditionID and 0 ~= ConditionID then
      self.UnlockConditionTable[ConditionID] = HouseInfo.ID
    end
  end
end

return s_BW_H_HouseUnlock
