local c_UMG_Common_GMEntrance_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_GMEntrance_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_GMEntrance_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_GMEntrance_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_GMEntrance_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_GMEntrance_Base:BindEvent_Button_GM_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:BindEvent_Button_GM_OnClicked Please override this function on Controller")
end

function c_UMG_Common_GMEntrance_Base:BindEvent_Button_Debug_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_GMEntrance_Base:BindEvent_Button_Debug_OnClicked Please override this function on Controller")
end

return c_UMG_Common_GMEntrance_Base
