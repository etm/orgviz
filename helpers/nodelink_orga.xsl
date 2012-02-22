<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:d="http://cpee.org/ns/organisation/1.0">
  <xsl:output method="text"/>
  <xsl:strip-space elements="*"/>

  <xsl:template match="/">
    <xsl:text>graph Orgasm {</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  rankdir=RL;</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  clusterrank=none;</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  nodesep=0.1;</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  ranksep=0.1;</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  fontnames=svg;</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  subgraph cluster_2 {</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  node [shape=box, fontname="sans-serif", fontsize="8", height=0.2, style=filled, fillcolor="#729fcf"];</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:apply-templates select="//d:units/d:unit"/>
    <xsl:text>  }</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  subgraph cluster_1 {</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:text>  node [shape=box, fontname="sans-serif", fontsize="8", height=0.2, style=filled, fillcolor="#ad7fa8"];</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:apply-templates select="//d:roles/d:role"/>
    <xsl:text>  }</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  node [shape=box, fontname="sans-serif", fontsize="8", height=0.2, style=filled, fillcolor="#ffffff"];</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:apply-templates select="//d:subjects/d:subject"/>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  node [shape=point, height=0.2, height=0.08, width=0.08, fillcolor="#ffffff"];</xsl:text><xsl:call-template name="print-newline"/>
    <xsl:call-template name="print-newline"/>

    <xsl:apply-templates select="//d:units/d:unit/d:parent"/>
    <xsl:call-template name="print-newline"/>

    <xsl:apply-templates select="//d:roles/d:role/d:parent"/>
    <xsl:call-template name="print-newline"/>

    <xsl:apply-templates select="//d:subjects/d:subject/d:relation"/>

    <xsl:text>}</xsl:text><xsl:call-template name="print-newline"/>
  </xsl:template>  

  <xsl:template match="//d:roles/d:role">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>" [id="entity_role_</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template match="//d:units/d:unit">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>" [id="entity_unit_</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template match="//d:units/d:unit/d:parent">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_unit_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_unit_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>_a"];</xsl:text>
    <xsl:call-template name="print-newline"/>
    
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_unit_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>_b"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template match="//d:roles/d:role/d:parent">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_role_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_role_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>_a"];</xsl:text>
    <xsl:call-template name="print-newline"/>
    
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>" [id="edge_role_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(text(),'&quot;','')"/>
    <xsl:text>_b"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template match="//d:subjects/d:subject">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>" [id="entity_subject_</xsl:text>
    <xsl:value-of select="translate(@id,'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template match="//d:subjects/d:subject/d:relation">
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>_a"];</xsl:text>
    <xsl:call-template name="print-newline"/>
    
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@role,'&quot;','')"/>
    <xsl:text>_b"];</xsl:text>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>"];</xsl:text>
    <xsl:call-template name="print-newline"/>

    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>_a"];</xsl:text>
    <xsl:call-template name="print-newline"/>
    
    <xsl:text>  "</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text> - </xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>" -- "</xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>" [id="edge_subject_</xsl:text>
    <xsl:value-of select="translate(../@id,'&quot;','')"/>
    <xsl:text>--</xsl:text>
    <xsl:value-of select="translate(@unit,'&quot;','')"/>
    <xsl:text>_b"];</xsl:text>
    <xsl:call-template name="print-newline"/>
  </xsl:template>

  <xsl:template name="print-newline">
    <xsl:text>
</xsl:text>
  </xsl:template>

</xsl:stylesheet>
