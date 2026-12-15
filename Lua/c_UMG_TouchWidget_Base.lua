local c_UMG_TouchWidget_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TouchWidget_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_TouchWidget_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TouchWidget_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TouchWidget_Base:OnShow Please override this function on Controller")
end

function c_UMG_TouchWidget_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TouchWidget_Base:OnHidden Please override this function on Controller")
end

function c_UMG_TouchWidget_Base:Button_GM_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_TouchWidget_Base:Button_GM_OnButtonClicked Please override this function on Controller")
end

return c_UMG_TouchWidget_Base
