local SystemFunctionType = require("Module.CommonSubModule.SubModule_SystemFunctionController.ModuleSystem.lt_SystemFunctionStateChangerHandle").SystemFunctionType
local SM_Common_ProjectionPuzzleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ProjectionPuzzleUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ProjectionPuzzleUI/SMC_Common_ProjectionPuzzleUI"):New()
SM_Common_ProjectionPuzzleUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ProjectionPuzzleUI/SL_Common_ProjectionPuzzleUI"):New()

function SM_Common_ProjectionPuzzleUI:OnInitialize(MainModuleConfig)
  self.bPlayStartAnimation = false
  local FunctionHandleParams = {
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ProjectionPuzzleHUD_Progress,
      WidgetName = "UMG_ProjectionPuzzle_Fight_Num"
    },
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ProjectionPuzzleHUD_ObjectSelect,
      WidgetName = "UMG_ProjectionPuzzle_Fight_List"
    }
  }
  for _, FunctionHandleParam in pairs(FunctionHandleParams) do
    local handle = self:InitializeSystemFunctionHandle(FunctionHandleParam)
    _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Main] BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent")
  end
end

function SM_Common_ProjectionPuzzleUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:OpenWidget(self, Proxy.FunctionHandleParam)
end

function SM_Common_ProjectionPuzzleUI:OnUnInitialize()
end

return SM_Common_ProjectionPuzzleUI
