local s_CSM_GFP_FloatingDescTipManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Json = require("Util/Json/dkjson")

function s_CSM_GFP_FloatingDescTipManager:OnConstruct(waitingList)
end

function s_CSM_GFP_FloatingDescTipManager:OnInitialize(waitingList)
  self.HandleOnCommonDescFloatingOpened = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCommonDescFloatingOpened, self, self.OnCommonDescFloatingOpened)
  self.DisplayData = {}
end

function s_CSM_GFP_FloatingDescTipManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_GFP_FloatingDescTipManager:OnActive()
end

function s_CSM_GFP_FloatingDescTipManager:OnClear(waitingList)
end

function s_CSM_GFP_FloatingDescTipManager:OnUnInitialize()
  if self.HandleOnCommonDescFloatingOpened then
    _SP.CppEventCenter:UnRegisterCppEvent(self.HandleOnCommonDescFloatingOpened)
    self.HandleOnCommonDescFloatingOpened = nil
  end
end

function s_CSM_GFP_FloatingDescTipManager:ShowFloatingDescTip(targetWidget, displayData, InOtherConfig)
  local OtherConfig = {}
  if InOtherConfig then
    for k, v in pairs(InOtherConfig) do
      OtherConfig[k] = v
    end
  end
  if OtherConfig.DisplayDirectionType == nil then
    OtherConfig.DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.Below
  end
  local FloatingWindowSystem = self:GetSubModuleOtherSystem("FloatingWindowSystem")
  if FloatingWindowSystem then
    FloatingWindowSystem:AddFloatingWindowToTarget(targetWidget, 10006, OtherConfig, displayData)
  end
end

function s_CSM_GFP_FloatingDescTipManager:OnCommonDescFloatingOpened()
  local PopupLinkWidget = _SP.UIManager:GetPopupLinkWidget()
  if not PopupLinkWidget then
    _SP.Logger.LogWarn("s_CSM_GFP_FloatingDescTipManager:OnCommonDescFloatingOpened PopupLinkWidget is nil")
    return
  end
  self.DisplayData = {}
  local content = PopupLinkWidget.PopupText
  if PopupLinkWidget and content and "" ~= content then
    if not self:ParserDescContent(content) then
      _SP.Logger.LogWarn("s_CSM_GFP_FloatingDescTipManager:OnCommonDescFloatingOpened ParserDescContent failed")
      return
    end
    self:ShowFloatingDescTip(PopupLinkWidget, self.DisplayData)
  end
end

function s_CSM_GFP_FloatingDescTipManager:ParserDescContent(content)
  if not content or "" == content then
    return false
  end
  local displayData, _, err = Json.decode(content)
  if type(displayData) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_GFP_FloatingDescTipManager:ParserDescContent json decode failed: " .. tostring(err))
    return false
  end
  self.DisplayData = displayData
  return true
end

return s_CSM_GFP_FloatingDescTipManager
