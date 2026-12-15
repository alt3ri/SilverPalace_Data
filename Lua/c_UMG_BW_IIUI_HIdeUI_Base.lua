local c_UMG_BW_IIUI_HIdeUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_HIdeUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_HIdeUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_HIdeUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_HIdeUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_HIdeUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_HIdeUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_IIUI_HIdeUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_HIdeUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_IIUI_HIdeUI_Base:BindEvent_Button_Exit_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_HIdeUI_Base:BindEvent_Button_Exit_OnReleased Please override this function on Controller")
end

return c_UMG_BW_IIUI_HIdeUI_Base
