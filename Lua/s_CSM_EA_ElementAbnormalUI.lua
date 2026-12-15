local s_CSM_EA_ElementAbnormalUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_EA_ElementAbnormalUI:OnConstruct(waitingList)
end

function s_CSM_EA_ElementAbnormalUI:OnInitialize(waitingList)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ElementAbnormal)
  if self.Handle then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_EA_ElementAbnormalUI : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("s_CSM_EA_ElementAbnormalUI : PlayerDetailSystem is nil")
    return
  end
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("s_CSM_EA_ElementAbnormalUI : OutsideAttributeModule is nil")
    return
  end
  self.MainUI = self.ViewModel:GetWidgetLuaObject("UMG_MainElementAbnormal")
end

function s_CSM_EA_ElementAbnormalUI:OnUnInitialize()
  if self.Handle then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_CSM_EA_ElementAbnormalUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_EA_ElementAbnormalUI:OnActive()
end

function s_CSM_EA_ElementAbnormalUI:OnClear(waitingList)
end

function s_CSM_EA_ElementAbnormalUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self:InitElementData(Params.ActiveParams.OpenElementAbnormal)
  self.MainUI:OpenSelfWidget()
end

function s_CSM_EA_ElementAbnormalUI:OnSystemFunctionDeActive()
end

function s_CSM_EA_ElementAbnormalUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_EA_ElementAbnormalUI:InitElementData(IDTable)
  self.ElementTable = {}
  local ElementEnum = _SP.DeepCopyTable(_SP.DataManager.DataEnumTypeConfig.ElementType, {})
  for _, v in pairs(ElementEnum) do
    self.ElementTable[v] = {
      Num = 0,
      Priority = v,
      Active = false
    }
  end
  self.CharacterTbl = IDTable
  for _, InstID in pairs(IDTable) do
    local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
    local ElementType = RoleInfo.Element_Type
    if self.ElementTable[ElementType] then
      self.ElementTable[ElementType].Num = self.ElementTable[ElementType].Num + 1
      self.ElementTable[ElementType].Active = true
    else
      _SP.Logger.LogWarn("s_CSM_EA_ElementAbnormalUI : PlayerDetailSystem is nil")
    end
  end
  local ActiveElementNum = 0
  self.bIsSliverActive = false
  for _, Info in pairs(self.ElementTable) do
    if Info.Num > 0 then
      ActiveElementNum = ActiveElementNum + 1
    end
  end
  if ActiveElementNum >= 3 then
    self.bIsSliverActive = true
  end
  table.sort(self.ElementTable, function(a, b)
    if a.Active == b.Active then
      if a.Num == b.Num then
        return a.Priority < b.Priority
      else
        return a.Num > b.Num
      end
    else
      return a.Active
    end
  end)
end

function s_CSM_EA_ElementAbnormalUI:GetElementTable()
  return self.ElementTable
end

function s_CSM_EA_ElementAbnormalUI:GetSliverActive()
  return self.bIsSliverActive
end

function s_CSM_EA_ElementAbnormalUI:GetAttributeParams(InElementType)
  local Params = {
    AbnElemMean = 0,
    Level = 0,
    LevelCoefficient = 0,
    Final = 0
  }
  if self.ElementTable[InElementType].Num <= 0 then
    local Temp = {
      {
        Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
        Content = Params.AbnElemMean
      },
      {
        Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
        Content = Params.Level
      },
      {
        Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
        Content = Params.LevelCoefficient
      },
      {
        Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
        Content = Params.Final
      }
    }
    return Temp
  end
  for k, InstID in pairs(self.CharacterTbl) do
    local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
    local ElementType = RoleInfo.Element_Type
    local Level = RoleInfo.level
    if InElementType == ElementType and Level > Params.Level then
      Params.Level = Level
    end
  end
  Params.LevelCoefficient = 35
  local a = 80
  local b = -80
  local Num = self.ElementTable[InElementType].Num
  local AbnElemAll = 0
  for k, InstID in pairs(self.CharacterTbl) do
    local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
    local ElementType = RoleInfo.Element_Type
    local AbnElem = self.OutsideAttributeModule:GetCharacterAttributeValue(InstID, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK_AbnElem_Master)
    if InElementType == ElementType then
      AbnElemAll = AbnElemAll + AbnElem
    end
  end
  local AverageAbnElem = AbnElemAll / Num
  Params.AbnElemMean = 1 + (AverageAbnElem + a) / (AverageAbnElem + b)
  Params.Final = Params.AbnElemMean * Params.Level * Params.LevelCoefficient
  local Temp = {
    {
      Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
      Content = Params.AbnElemMean
    },
    {
      Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
      Content = Params.Level
    },
    {
      Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
      Content = Params.LevelCoefficient
    },
    {
      Type = _SP.DataManager.DataEnumTypeConfig.AnnotationParamsType.CustomStr,
      Content = Params.Final
    }
  }
  return Temp
end

return s_CSM_EA_ElementAbnormalUI
