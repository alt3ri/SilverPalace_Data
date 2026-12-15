local s_CSM_GM_GameplayFastTravelDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_GameplayFastTravelDebugPanel:OnConstruct()
  self.FastTravelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameplayFastTravelDebugTable)
end

function s_CSM_GM_GameplayFastTravelDebugPanel:OnInitialize()
  self.Title = "\231\142\169\230\179\149\229\191\171\233\128\159\231\167\187\229\138\168"
  self.Desc = "\229\164\167\228\184\150\231\149\140\231\142\169\230\179\149\229\191\171\233\128\159\231\167\187\229\138\168"
  self.TransmitSystem = _SP.ModuleManager.CurrentModule:GetSubModule("TransmitSystem")
  if self.TransmitSystem == nil then
    return
  end
  self:UpdateGMPanel()
end

function s_CSM_GM_GameplayFastTravelDebugPanel:OnUnInitialize()
end

function s_CSM_GM_GameplayFastTravelDebugPanel:UpdateGMPanel()
  if self.FastTravelTable == nil then
    return
  end
  for idx, v in ipairs(self.FastTravelTable) do
    local ButtonText = idx .. " " .. v.Name
    
    local function Closure()
      self:Execute(v.Location)
    end
  end
end

function s_CSM_GM_GameplayFastTravelDebugPanel:Execute(Location)
  _SP.Logger.Log(string.format("s_CSM_GM_GameplayFastTravelDebugPanel:Execute, Location=%s", tostring(Location)))
  local Trans = _SP.TypeConversion.NewTransform(Location, _SP.BaseType.FRotator:new(0, 0, 0))
  self.TransmitSystem:TransmitByTransform(Trans)
end

return s_CSM_GM_GameplayFastTravelDebugPanel
