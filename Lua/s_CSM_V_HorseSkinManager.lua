local s_CSM_V_HorseSkinManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function IsPositiveInteger(Value)
  return type(Value) == "number" and Value > 0 and 0 == Value % 1
end

function s_CSM_V_HorseSkinManager:OnConstruct(waitingList)
end

function s_CSM_V_HorseSkinManager:OnInitialize(waitingList)
end

function s_CSM_V_HorseSkinManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_V_HorseSkinManager:OnActive()
end

function s_CSM_V_HorseSkinManager:OnClear(waitingList)
end

function s_CSM_V_HorseSkinManager:OnUnInitialize()
end

function s_CSM_V_HorseSkinManager:GetCharacterSkinPawnIDByVehicleSkinID(VehicleSkinID)
  if not IsPositiveInteger(VehicleSkinID) then
    return nil
  end
  local SkinData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, VehicleSkinID)
  local CharacterSkinPawnID = SkinData and SkinData.CharaterSkinPawnID or nil
  if not IsPositiveInteger(CharacterSkinPawnID) then
    return nil
  end
  return CharacterSkinPawnID
end

return s_CSM_V_HorseSkinManager
