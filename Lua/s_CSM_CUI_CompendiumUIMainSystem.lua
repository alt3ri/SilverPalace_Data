local s_CSM_CUI_CompendiumUIMainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CUI_CompendiumUIMainSystem:OnConstruct(waitingList)
end

function s_CSM_CUI_CompendiumUIMainSystem:OnInitialize(waitingList)
  self.P_CompendiumType = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable)
  self.P_CompendiumContent = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable)
  self.CompendiumDataModule = self:GetOtherSubModule("Compendium")
  self.CompendiumType2Contents = nil
  self.CompendiumType2UnlockRecords = {}
  self.SwitcherParams = nil
end

function s_CSM_CUI_CompendiumUIMainSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CUI_CompendiumUIMainSystem:OnActive()
end

function s_CSM_CUI_CompendiumUIMainSystem:OnClear(waitingList)
end

function s_CSM_CUI_CompendiumUIMainSystem:OnUnInitialize()
end

function s_CSM_CUI_CompendiumUIMainSystem:BuildCompendiumType2Contents()
  local CompendiumType2Contents = {}
  for _, data in pairs(self.P_CompendiumType) do
    if not CompendiumType2Contents[data.ID] then
      CompendiumType2Contents[data.ID] = {}
    end
    CompendiumType2Contents[data.ID] = {
      CompendiumType = data.CompendiumType,
      Name = data.Name,
      Icon = data.Icon,
      Order = data.Order
    }
    local ContentList, UnlockCount = {}, 0
    for index, content in pairs(self.P_CompendiumContent) do
      if content.CompendiumTypeId == data.ID and content.Order then
        local CompendiumState = self.CompendiumDataModule:GetCompendiumStateById(content.ID)
        if CompendiumState == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
          UnlockCount = UnlockCount + 1
        end
        content.State = CompendiumState
        ContentList[#ContentList + 1] = content
      end
    end
    table.sort(ContentList, function(a, b)
      if a.State ~= b.State then
        return a.State > b.State
      end
      if a.Order ~= b.Order then
        return a.Order < b.Order
      end
      return a.ID < b.ID
    end)
    CompendiumType2Contents[data.ID].ContentList = ContentList
    CompendiumType2Contents[data.ID].UnlockCount = UnlockCount
  end
  self.CompendiumType2Contents = CompendiumType2Contents
end

function s_CSM_CUI_CompendiumUIMainSystem:GetCompendiumType2Contents()
  return self.CompendiumType2Contents
end

function s_CSM_CUI_CompendiumUIMainSystem:GetCompendiumOrderByType(CompendiumType)
  local CompendiumOrder
  if self.CompendiumType2Contents and CompendiumType then
    for id, data in pairs(self.CompendiumType2Contents) do
      if data.CompendiumType == CompendiumType then
        CompendiumOrder = data.Order
        break
      end
    end
  end
  return CompendiumOrder
end

function s_CSM_CUI_CompendiumUIMainSystem:SetSwitcherParams(SwitcherParams)
  self.SwitcherParams = SwitcherParams
end

function s_CSM_CUI_CompendiumUIMainSystem:GetSwitcherParams()
  return self.SwitcherParams
end

function s_CSM_CUI_CompendiumUIMainSystem:IsMainPageIndex(Index)
  return nil == Index or 0 == Index
end

return s_CSM_CUI_CompendiumUIMainSystem
