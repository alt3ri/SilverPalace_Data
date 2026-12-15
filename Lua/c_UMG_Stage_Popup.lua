local UMG_Stage_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function UMG_Stage_Popup:OnInitialize()
  _SP.Logger.LogWarn("UMG_Stage_Popup:OnInitialize Please override this function on Controller")
end

function UMG_Stage_Popup:OnUnInitialize()
  _SP.Logger.LogWarn("UMG_Stage_Popup:OnUnInitialize Please override this function on Controller")
end

function UMG_Stage_Popup:OnShow()
  _SP.Logger.LogWarn("UMG_Stage_Popup:OnShow Please override this function on Controller")
end

function UMG_Stage_Popup:OnHidden()
  _SP.Logger.LogWarn("UMG_Stage_Popup:OnHidden Please override this function on Controller")
end

return UMG_Stage_Popup
