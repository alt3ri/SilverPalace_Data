local c_UMG_7Day_Sign_BG_1_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_7Day_Sign_BG_1_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_7Day_Sign_BG_1_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_7Day_Sign_BG_1_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1_Base:OnShow Please override this function on Controller")
end

function c_UMG_7Day_Sign_BG_1_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_7Day_Sign_BG_1_Base:OnHidden Please override this function on Controller")
end

return c_UMG_7Day_Sign_BG_1_Base
