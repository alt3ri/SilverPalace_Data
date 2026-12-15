local s_CSM_HR_HorseRaceActorManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HorseRaceActorManager:OnConstruct()
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if nil == CharacterPawnIDTable then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", nil, nil, "s_CSM_HR_HorseRaceDisplaySystem:OnConstruct() CharacterPawnIDTable == nil")
    return
  end
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil == CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "s_CSM_HR_HorseRaceDisplaySystem:OnConstruct() CharacterClientTable == nil")
    return
  end
  self.USPHorseRaceActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPHorseRaceActorManager.StaticClass())
  if nil == self.USPHorseRaceActorManager then
    _SP.Logger.LogError("s_CSM_HR_HorseRaceDisplaySystem:OnConstruct() self.USPTeamCharacterManager == nil")
    return
  end
  local CharacterIDs_LuaArray = _SP.BaseType.TArray.New()
  local PawnIDs_LuaArray = _SP.BaseType.TArray.New()
  for _, v in pairs(CharacterPawnIDTable) do
    CharacterIDs_LuaArray:Add(v.ID)
    PawnIDs_LuaArray:Add(v.PawnID)
  end
  self.USPHorseRaceActorManager:InitCharacterID2PawnIDMap(_SP.TypeConversion.toUETArray(CharacterIDs_LuaArray), _SP.TypeConversion.toUETArray(PawnIDs_LuaArray))
  local CharacterIDs_LuaArray = _SP.BaseType.TArray.New()
  local CharacterPartGroupNames_LuaArray = _SP.BaseType.TArray.New()
  for _, v in pairs(CharacterClientTable) do
    if v.HorseGroupName then
      CharacterIDs_LuaArray:Add(v.ID)
      CharacterPartGroupNames_LuaArray:Add(v.HorseGroupName)
    end
  end
  self.USPHorseRaceActorManager:SetCharacterPartGroupName(_SP.TypeConversion.toUETArray(CharacterIDs_LuaArray), _SP.TypeConversion.toUETArray(CharacterPartGroupNames_LuaArray, _SP.TypeConversion.CppBaseType.string))
end

function s_CSM_HR_HorseRaceActorManager:OnInitialize()
  if not self.USPHorseRaceActorManager then
    _SP.Logger.LogWarn("s_CSM_HR_HorseRaceActorManager.USPHorseRaceActorManager is nil, please update plugin folder and rebuild c++")
    return
  end
  self.USPHorseRaceActorManager:OnLuaDriverInitialize()
end

function s_CSM_HR_HorseRaceActorManager:OnUnInitialize()
  if not self.USPHorseRaceActorManager then
    _SP.Logger.LogWarn("s_CSM_HR_HorseRaceActorManager.USPHorseRaceActorManager is nil, please update plugin folder and rebuild c++")
    return
  end
  self.USPHorseRaceActorManager:ResetSystem()
end

function s_CSM_HR_HorseRaceActorManager:SetHorseRaceCharacter(CharacterID)
  if not self.USPHorseRaceActorManager then
    _SP.Logger.LogWarn("s_CSM_HR_HorseRaceActorManager.USPHorseRaceActorManager is nil, please update plugin folder and rebuild c++")
    return
  end
  self.USPHorseRaceActorManager:SetHorseRaceCharacter(CharacterID)
end

return s_CSM_HR_HorseRaceActorManager
