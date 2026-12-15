local c_UMG_Guided_Content_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Guided_Content_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Guided_Content_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Guided_Content_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Guided_Content_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Guided_Content_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Guided_Content_Base:OnShow Please override this function on Controller")
end

function c_UMG_Guided_Content_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Guided_Content_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Guided_Content_Base
