--Glyphra Compass
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,Glyphra.SET))
	e2:SetValue(300)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.target)
	e3:SetOperation(s.operation)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,9))
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_FZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1,{id,1})
	e4:SetTarget(s.movetarget)
	e4:SetOperation(s.moveoperation)
	c:RegisterEffect(e4)
end
s.listed_series={Glyphra.SET}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE|LOCATION_SZONE) and Glyphra.IsArrowTarget(chkc) end
	if chk==0 then return Duel.IsExistingTarget(Glyphra.IsArrowTarget,tp,LOCATION_MZONE|LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,Glyphra.IsArrowTarget,tp,LOCATION_MZONE|LOCATION_SZONE,0,1,1,nil)
end
function s.operation(e,tp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e)
		or not Glyphra.IsArrowTarget(tc) then return end
	Glyphra.AddArrowPair(tc,c,Glyphra.SelectArrowPair(tp,id,1))
end
function s.movefilter(c)
	return c:IsFaceup() and c:IsSetCard(Glyphra.SET) and c:IsMonster()
end
function s.freezones(tp)
	local zones=0
	for seq=0,4 do
		if Duel.CheckLocation(tp,LOCATION_MZONE,seq) then zones=zones|(1<<seq) end
	end
	return zones
end
function s.movetarget(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.movefilter(chkc) end
	if chk==0 then return s.freezones(tp)~=0 and Duel.IsExistingTarget(s.movefilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.movefilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.moveoperation(e,tp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:IsLocation(LOCATION_FZONE)
		or not tc or not tc:IsRelateToEffect(e) or not tc:IsControler(tp) or not tc:IsLocation(LOCATION_MZONE)
		or not s.movefilter(tc) or tc:IsImmuneToEffect(e) then return end
	local zones=s.freezones(tp)
	if zones==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
	local seq=math.log(Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,~zones),2)
	Duel.MoveSequence(tc,seq)
end
