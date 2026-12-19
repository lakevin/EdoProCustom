--Glyphra Cartographer
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,0))
	e:SetType(EFFECT_TYPE_IGNITION)
	e:SetRange(LOCATION_MZONE)
	e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e:SetCountLimit(1,id)
	e:SetTarget(s.target)
	e:SetOperation(s.operation)
	c:RegisterEffect(e)
	Glyphra.AddHandSummon(c,id,5,1,function(e,tp)
		return Duel.IsExistingMatchingCard(Glyphra.IsLinkMonster,tp,LOCATION_MZONE,0,1,nil)
	end)
end
s.listed_series={Glyphra.SET}
function s.hasarrows(c)
	return c:GetLinkMarker()~=0
end
function s.rescon(g)
	return g:IsExists(s.hasarrows,1,nil)
end
function s.filter(c,e)
	return Glyphra.IsArrowTarget(c) and c:IsCanBeEffectTarget(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE|LOCATION_SZONE) and Glyphra.IsArrowTarget(chkc) end
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE|LOCATION_SZONE,0,nil,e)
	if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,0) end
	local tg=aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,1,tp,HINTMSG_TARGET)
	Duel.SetTargetCard(tg)
end
function s.operation(e,tp)
	local g=Duel.GetTargetCards(e):Filter(function(c) return c:IsControler(tp) and Glyphra.IsArrowTarget(c) end,nil)
	if #g~=2 then return end
	local donors=g:Filter(s.hasarrows,nil)
	if #donors==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local donor=donors:Select(tp,1,1,nil):GetFirst()
	local arrows=donor:GetLinkMarker()
	g:RemoveCard(donor)
	local recipient=g:GetFirst()
	if recipient:IsImmuneToEffect(e) then return end
	--Snapshot current arrows; later changes or removal of the donor do not matter.
	for i,bit in ipairs({0x80,0x2,0x8,0x20,0x40,0x100,0x1,0x4}) do
		if arrows&bit~=0 then
			Glyphra.AddArrowPair(recipient,e:GetHandler(),bit,aux.Stringid(id,5+i))
		end
	end
end
