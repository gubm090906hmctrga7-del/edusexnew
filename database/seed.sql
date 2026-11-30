-- =====================================================================
--  EducSex Villa Victoria — Datos iniciales (seed)
--  Archivo: database/seed.sql   (ejecutar DESPUÉS de schema.sql)
--
--  Reglas de contenido:
--   * Todas las estadísticas provienen de fuentes oficiales (INEGI, CONAPO,
--     IGECEM, CONEVAL/Secretaría de Bienestar). Las cifras calculadas a partir
--     de microdatos del INEGI se identifican como "cálculo propio".
--   * Los centros de salud son establecimientos con Clave Única de
--     Establecimientos de Salud (CLUES) publicada por la Secretaría de Salud.
--   * No existe una colaboración formal confirmada entre este proyecto
--     escolar e IMSS-Bienestar u otra institución de salud.
-- =====================================================================

truncate public.chat_metricas, public.chat_respuestas, public.respuestas, public.evaluaciones,
         public.opciones_respuesta, public.preguntas, public.cuestionarios, public.estadisticas,
         public.centros_salud, public.mitos_realidades, public.contenidos_educativos
  restart identity cascade;

-- ---------------------------------------------------------------------
-- 1. Contenidos educativos
-- ---------------------------------------------------------------------
insert into public.contenidos_educativos (seccion, titulo, resumen, cuerpo, icono, fuente_nombre, fuente_url, orden) values

-- 1.1 Marco normativo
('normativa', 'Ley General de los Derechos de Niñas, Niños y Adolescentes',
 'La ley reconoce el derecho de las y los adolescentes a la protección de la salud, incluida la orientación sobre salud sexual y reproductiva.',
 $t$La Ley General de los Derechos de Niñas, Niños y Adolescentes (LGDNNA, 2014) establece que las autoridades deben garantizar el derecho a la protección de la salud de todas las personas menores de 18 años.

En su artículo 50, la ley obliga a las autoridades a:
- Establecer medidas para prevenir embarazos de niñas y adolescentes.
- Proporcionar asesoría y orientación sobre salud sexual y reproductiva.
- Asegurar atención médica respetuosa e integral durante el embarazo, el parto y el puerperio.

Además, la ley reconoce el derecho a la educación, a una vida libre de violencia, a la intimidad y a la participación. Un embarazo no debe ser motivo de discriminación ni de expulsión escolar.$t$,
 'bi-bank', 'Cámara de Diputados. Ley General de los Derechos de Niñas, Niños y Adolescentes (texto vigente)', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 1),

('normativa', 'NOM-047-SSA2-2015: atención a la salud de adolescentes',
 'Norma Oficial Mexicana que fija los criterios de atención integral a la salud de personas de 10 a 19 años, incluida la salud sexual y reproductiva.',
 $t$La NOM-047-SSA2-2015, "Para la atención a la salud del Grupo Etario de 10 a 19 años de edad", es obligatoria para las instituciones de salud públicas y privadas del país.

Puntos importantes para estudiantes:
- La atención debe ser respetuosa, sin discriminación y con perspectiva de género.
- Incluye la promoción de la salud, la prevención y la orientación-consejería en salud sexual y reproductiva.
- Se debe proteger la confidencialidad de la persona adolescente.
- Considera la detección de violencia, consumo de sustancias y problemas de salud mental.

Si acudes a una unidad de salud, tienes derecho a recibir información clara, adecuada a tu edad y sin juicios.$t$,
 'bi-clipboard2-pulse', 'Secretaría de Salud. NOM-047-SSA2-2015, publicada en el Diario Oficial de la Federación (DOF), 12/08/2015', 'https://www.dof.gob.mx/', 2),

('normativa', 'Estrategia Nacional para la Prevención del Embarazo en Adolescentes (ENAPEA)',
 'Política pública federal que coordina a instituciones para reducir el embarazo adolescente con enfoque de derechos.',
 $t$La ENAPEA se puso en marcha en 2015 y es coordinada por el Consejo Nacional de Población (CONAPO). Sus metas al año 2030 son:
- Erradicar los nacimientos en niñas menores de 15 años.
- Reducir a la mitad la tasa de fecundidad de las adolescentes de 15 a 19 años.

En cada entidad federativa funciona un Grupo Estatal para la Prevención del Embarazo en Adolescentes (GEPEA). En el Estado de México, el GEPEA publica informes anuales sobre las acciones realizadas.

La estrategia se basa en educación integral en sexualidad, acceso a servicios de salud amigables, oportunidades educativas y prevención de la violencia sexual.$t$,
 'bi-diagram-3', 'Consejo Nacional de Población (CONAPO) / GEPEA Estado de México. Informe 2021', 'https://www.gob.mx/cms/uploads/attachment/file/718625/GEPEA_ESTADO_DE_MEXICO_Informe_2021.pdf', 3),

('normativa', 'NOM-046-SSA2-2005: atención a la violencia sexual',
 'Toda persona que sufre violencia sexual tiene derecho a atención médica urgente, anticoncepción de emergencia y acompañamiento.',
 $t$La NOM-046-SSA2-2005, "Violencia familiar, sexual y contra las mujeres. Criterios para la prevención y atención", obliga a las instituciones de salud a:
- Brindar atención médica y psicológica inmediata a víctimas de violencia sexual.
- Ofrecer anticoncepción de emergencia y profilaxis para infecciones de transmisión sexual.
- Informar sobre sus derechos y canalizar a instancias de apoyo.

La violencia sexual nunca es culpa de quien la sufre. Si te ocurrió a ti o a alguien que conoces, llama al 911 o acude a la unidad de salud más cercana.$t$,
 'bi-shield-exclamation', 'Secretaría de Salud. NOM-046-SSA2-2005 (modificación publicada en el DOF en 2016)', 'https://www.dof.gob.mx/', 4),

-- 1.2 Derechos sexuales y reproductivos
('derechos', 'Tus derechos sexuales y reproductivos',
 'Derechos humanos relacionados con la sexualidad, reconocidos por la Constitución, las leyes y los tratados internacionales.',
 $t$Como adolescente tienes derecho a:
- Decidir de forma libre e informada sobre tu cuerpo y tu sexualidad.
- Ejercer y disfrutar tu sexualidad de manera placentera, segura y sin violencia, cuando tú lo decidas.
- Manifestar públicamente tus afectos y vivir sin discriminación por tu orientación sexual o identidad de género.
- Recibir educación integral en sexualidad, científica y laica.
- Recibir información veraz sobre métodos anticonceptivos y prevención de infecciones de transmisión sexual.
- Acceder a servicios de salud sexual y reproductiva gratuitos, confidenciales y de calidad.
- Decidir si tener o no hijas o hijos, cuántos y cuándo.
- La privacidad y a que se respete la confidencialidad de tu información.
- Participar en las decisiones y políticas que afectan a las juventudes.

Estos derechos se resumen en la Cartilla de Derechos Sexuales de Adolescentes y Jóvenes, difundida por instituciones públicas de México.$t$,
 'bi-heart', 'Cartilla de Derechos Sexuales de Adolescentes y Jóvenes (CNDH, CONAPRED, IMJUVE y otras instituciones)', null, 1),

('derechos', 'Consentimiento: sólo sí es sí',
 'El consentimiento es un acuerdo libre, informado, entusiasta, específico y que se puede retirar en cualquier momento.',
 $t$El consentimiento es la base de cualquier relación sana. Para que exista:
- Debe ser libre: sin presión, amenazas, chantaje ni miedo.
- Debe ser informado: ambas personas saben a qué dicen que sí.
- Es específico: aceptar una cosa no significa aceptar todo.
- Es reversible: puedes cambiar de opinión en cualquier momento, incluso si ya habías dicho que sí.
- No existe si la persona está dormida, inconsciente o bajo los efectos del alcohol o drogas.

El silencio o no decir "no" no es consentimiento. Tampoco lo es aceptar por miedo a perder a la pareja.

La ley protege especialmente a niñas, niños y adolescentes: un adulto que tiene actividad sexual con una persona menor de edad puede cometer un delito. Si alguien te presiona o te hace daño, busca ayuda: 911.$t$,
 'bi-hand-thumbs-up', 'NOM-046-SSA2-2005; Ley General de Acceso de las Mujeres a una Vida Libre de Violencia', null, 2),

('derechos', 'Prevención del embarazo adolescente',
 'Existen métodos anticonceptivos seguros y gratuitos en los servicios públicos de salud. Conocerlos te ayuda a decidir.',
 $t$Prevenir un embarazo no planeado empieza con información confiable:
- Postergar el inicio de la vida sexual es una opción válida y respetable.
- Si decides tener relaciones, usa condón en cada relación: es el único método que además protege contra la mayoría de las infecciones de transmisión sexual (ITS).
- La doble protección (condón + otro método) es la combinación más eficaz.
- Los métodos de larga duración, como el implante subdérmico y el DIU, son muy eficaces y pueden usarse en la adolescencia, según la Organización Mundial de la Salud.
- La anticoncepción de emergencia sirve sólo para casos de emergencia (por ejemplo, si el condón se rompió) y es más eficaz cuanto antes se tome.

En los Servicios Amigables de las unidades de salud públicas puedes recibir orientación y métodos anticonceptivos sin costo.$t$,
 'bi-shield-check', 'Organización Mundial de la Salud. Planificación familiar / métodos anticonceptivos (nota descriptiva)', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 3),

('derechos', 'Acceso a servicios de salud: los Servicios Amigables',
 'Espacios dentro de unidades de salud públicas para atender a adolescentes de forma gratuita, confidencial y sin juicios.',
 $t$Los Servicios Amigables para Adolescentes son espacios de la Secretaría de Salud donde personal capacitado brinda:
- Orientación y consejería en salud sexual y reproductiva.
- Métodos anticonceptivos, incluida la anticoncepción de emergencia.
- Información sobre prevención de ITS y VIH.
- Apoyo en temas de salud emocional, violencia y adicciones, con canalización cuando se requiere.

En Villa Victoria, el Directorio de Servicios Amigables 2018 de la Secretaría de Salud registra este servicio en el Hospital Municipal Guadalupe Victoria (cabecera municipal) y en el Centro de Salud de San Marcos de la Loma. Consulta el mapa de centros de salud para ver ubicación y contacto, y confirma horarios antes de acudir.$t$,
 'bi-hospital', 'Secretaría de Salud. Directorio de Servicios Amigables 2018, Estado de México', 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf', 4),

('derechos', '¿Cómo reconocer información confiable?',
 'No todo lo que circula en redes sociales es cierto. Aprende a revisar la fuente antes de creer o compartir.',
 $t$Antes de confiar en un consejo sobre sexualidad, pregúntate:
- ¿Quién lo publica? Prefiere instituciones de salud (Secretaría de Salud, IMSS, OMS) y personal de salud identificado.
- ¿Cita fuentes o estudios? Desconfía de "a mi prima le funcionó".
- ¿Promete resultados milagrosos o vende un producto?
- ¿Es reciente?

Si tienes dudas, acude a un Servicio Amigable o consulta con personal de salud. En este sitio cada contenido indica su fuente.$t$,
 'bi-search', 'Organización Mundial de la Salud', 'https://www.who.int/es', 5),

-- 1.3 Impacto del embarazo temprano
('impacto', 'Metas personales y proyecto de vida',
 'Un proyecto de vida es el plan que haces para lograr lo que quieres. Las decisiones sobre sexualidad forman parte de él.',
 $t$Pensar en tu proyecto de vida te ayuda a tomar decisiones conscientes:
- ¿Qué quieres estudiar? ¿En qué te gustaría trabajar?
- ¿Qué metas tienes para los próximos 5 años?
- ¿Qué apoyos y recursos necesitas para lograrlo?

Un embarazo no planeado en la adolescencia puede cambiar los tiempos de ese proyecto. Esto no significa que las metas se pierdan, pero sí que suele requerir más apoyo de la familia, la escuela y la comunidad.

Planear no es sólo evitar riesgos: es decidir con libertad cuándo y cómo quieres vivir cada etapa.$t$,
 'bi-signpost-split', 'CONAPO. Estrategia Nacional para la Prevención del Embarazo en Adolescentes', null, 1),

('impacto', 'Continuidad educativa',
 'Las adolescentes embarazadas y las madres y padres adolescentes tienen derecho a seguir estudiando.',
 $t$El derecho a la educación no se pierde por un embarazo. Ninguna escuela puede expulsar ni discriminar a una estudiante por estar embarazada.

Los datos muestran el reto: según el cálculo propio con microdatos del INEGI (natalidad 2022), sólo el 10.6 % de las madres adolescentes residentes en Villa Victoria contaba con preparatoria, frente al 24.9 % en el Estado de México.

Para continuar los estudios:
- Habla con orientación educativa o la dirección del plantel sobre opciones de horario y justificación de faltas médicas.
- Infórmate sobre becas para estudiantes de educación media superior.
- Apóyate en tu familia y en las redes comunitarias para el cuidado del bebé.$t$,
 'bi-mortarboard', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', 2),

('impacto', 'Desarrollo profesional',
 'Terminar el bachillerato y continuar con estudios técnicos o superiores amplía las oportunidades de empleo e ingreso.',
 $t$La escolaridad influye en las oportunidades laborales. En Villa Victoria, el 67.7 % de la población ocupada recibía ingresos de hasta dos salarios mínimos en 2020 (CONAPO).

Un embarazo temprano puede retrasar la formación profesional, sobre todo cuando no hay redes de apoyo. Por eso es importante:
- Conocer la oferta de carreras técnicas del CECyTEM y otras opciones.
- Planear tiempos: cuándo estudiar, cuándo trabajar, cuándo formar una familia.
- Saber que, si ya eres mamá o papá, también puedes seguir formándote.$t$,
 'bi-briefcase', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', 3),

('impacto', 'Bienestar socioemocional',
 'Un embarazo no planeado puede generar estrés, miedo o tristeza. Pedir ayuda es una señal de fortaleza.',
 $t$Es normal sentir confusión o miedo ante un embarazo no planeado. Algunas recomendaciones:
- Habla con una persona adulta de confianza.
- Acude a un Servicio Amigable: ahí también hay orientación psicológica o canalización.
- Evita aislarte y cuida tu descanso y alimentación.

Si sientes que no puedes más o piensas en hacerte daño, llama a la Línea de la Vida (800 911 2000, gratuita, las 24 horas) o al 911.$t$,
 'bi-emoji-smile', 'Secretaría de Salud. Línea de la Vida', null, 4),

('impacto', 'Responsabilidad compartida',
 'La prevención y la crianza son responsabilidad de ambas personas, no sólo de las mujeres.',
 $t$La responsabilidad sexual y reproductiva es compartida:
- Ambas personas deciden sobre el uso de métodos anticonceptivos.
- Los hombres adolescentes también pueden acudir a Servicios Amigables y obtener condones.
- Si ocurre un embarazo, la responsabilidad de cuidado y manutención corresponde a ambos progenitores.

Según el cálculo propio con microdatos del INEGI 2022, el 83.3 % de las madres adolescentes de Villa Victoria vivía en unión libre al momento del registro. Hablar de corresponsabilidad ayuda a construir relaciones más justas.$t$,
 'bi-people', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', 5),

('impacto', 'Redes de apoyo',
 'Familia, escuela, servicios de salud y comunidad forman la red que puede acompañarte.',
 $t$Una red de apoyo son las personas e instituciones a las que puedes acudir:
- Familia y amistades de confianza.
- Orientación educativa y docentes del plantel.
- Servicios Amigables y unidades de salud (consulta el mapa de este sitio).
- Línea de la Vida: 800 911 2000 (salud mental y adicciones, 24 horas).
- Emergencias: 911.

Identificar tu red antes de necesitarla te ayudará a actuar con calma.$t$,
 'bi-diagram-2', 'Secretaría de Salud', null, 6),

-- 1.4 Información institucional
('institucional', 'IMSS-Bienestar y los servicios de salud en el Estado de México',
 'Qué es IMSS-Bienestar, su relación con los servicios de salud del Estado de México y qué se sabe sobre Villa Victoria.',
 $t$IMSS-Bienestar es el organismo público que brinda servicios de salud gratuitos a personas sin seguridad social.

- El 10 de octubre de 2023 la gobernadora del Estado de México firmó, junto con otras entidades, el convenio de Cobertura Universal Gratuita en Servicios de Salud con el gobierno federal.
- En julio de 2025 se informó públicamente la integración de 20 unidades médicas del Estado de México (8 hospitales y 12 centros de salud) a IMSS-Bienestar. En las fuentes consultadas no aparece el Hospital Municipal Guadalupe Victoria de Villa Victoria entre ellas.

Por lo anterior, este proyecto NO afirma qué institución opera actualmente cada unidad de Villa Victoria: los registros oficiales disponibles (2018–2020) las identifican como unidades de la Secretaría de Salud del Estado de México (claves CLUES "MCSSA"). Antes de acudir, confirma el servicio por teléfono o en el sitio de IMSS-Bienestar.

Importante: EducSex Villa Victoria es un proyecto escolar y NO tiene un convenio de colaboración formal con IMSS-Bienestar ni con otra institución de salud.$t$,
 'bi-building', 'IMSS-Bienestar (sitio oficial); notas públicas del Gobierno del Estado de México (2023 y 2025)', 'https://www.imssbienestar.gob.mx/', 1),

('institucional', 'Hospital Municipal Guadalupe Victoria (Villa Victoria)',
 'Hospital integral comunitario de la cabecera municipal con Servicio Amigable para adolescentes registrado en el directorio oficial.',
 $t$Datos de fuentes oficiales:
- Nombre en el Plan Maestro de Infraestructura (2020): Hospital Guadalupe Victoria Bicentenario, tipología Hospital Integral (Comunitario).
- CLUES: MCSSA008320.
- Domicilio (Directorio de Servicios Amigables 2018): Av. Lázaro Cárdenas 25, col. Centro, Villa Victoria, C.P. 50960.
- Teléfono publicado: 726 251 6324.
- Servicio Amigable: turno matutino, de lunes a viernes, con métodos anticonceptivos disponibles (condón masculino y femenino, parche, implante, hormonales orales e inyectables, DIU y anticoncepción de emergencia), según el directorio 2018.

Los horarios y servicios pueden haber cambiado: confirma por teléfono antes de acudir.$t$,
 'bi-hospital', 'Secretaría de Salud: Directorio de Servicios Amigables 2018 y Plan Maestro de Infraestructura Física en Salud (febrero 2020)', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf', 2),

('institucional', 'Líneas de ayuda',
 'Teléfonos gratuitos para emergencias y apoyo emocional.',
 $t$- Emergencias (policía, ambulancia, violencia): 911.
- Línea de la Vida (salud mental, crisis emocional y adicciones): 800 911 2000, gratuita, las 24 horas.

Si estás en peligro inmediato, llama al 911.$t$,
 'bi-telephone', 'Secretaría de Salud; Sistema Nacional de Atención de Llamadas de Emergencia 911', null, 3),

('institucional', 'Sobre este proyecto',
 'EducSex Villa Victoria es un proyecto escolar de estudiantes del CECyTEM con fines educativos.',
 $t$Este sitio fue desarrollado por estudiantes del Colegio de Estudios Científicos y Tecnológicos del Estado de México (CECyTEM) como proyecto académico.

- No sustituye la consulta médica ni la orientación profesional.
- El chat de orientación es un asistente automático basado en reglas (no utiliza inteligencia artificial) y no realiza diagnósticos.
- Las estadísticas provienen de fuentes oficiales citadas en cada gráfica.$t$,
 'bi-mortarboard', 'Equipo EducSex Villa Victoria', null, 4);

-- ---------------------------------------------------------------------
-- 2. Mitos y realidades
-- ---------------------------------------------------------------------
insert into public.mitos_realidades (afirmacion, es_mito, explicacion, fuente_nombre, fuente_url, orden) values
('La primera vez que tienes relaciones sexuales no te puedes embarazar.', true,
 'Falso. Un embarazo puede ocurrir desde la primera relación sexual con penetración sin protección, siempre que haya ovulación. No existe ninguna protección "por ser la primera vez".',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 1),
('El retiro o "terminar afuera" es un método anticonceptivo seguro.', true,
 'Falso. El coito interrumpido es uno de los métodos menos eficaces: el líquido preeyaculatorio puede contener espermatozoides y el retiro a tiempo no siempre ocurre. Tampoco protege contra infecciones de transmisión sexual.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 2),
('El condón, usado correctamente en cada relación, protege contra el embarazo y la mayoría de las infecciones de transmisión sexual.', false,
 'Realidad. El condón masculino o femenino es el único método que ofrece doble protección. Debe usarse desde el inicio hasta el final de cada relación y revisar su fecha de caducidad.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 3),
('Usar dos condones al mismo tiempo protege más.', true,
 'Falso. Usar dos condones (o un condón masculino y uno femenino juntos) aumenta la fricción y la probabilidad de que se rompan. Se usa uno solo, de forma correcta.',
 'Secretaría de Salud', null, 4),
('La pastilla de anticoncepción de emergencia es abortiva.', true,
 'Falso. La anticoncepción de emergencia actúa principalmente impidiendo o retrasando la ovulación; no interrumpe un embarazo ya establecido. Es un método de respaldo, no de uso habitual.',
 'Organización Mundial de la Salud. Anticoncepción de emergencia', 'https://www.who.int/es/news-room/fact-sheets/detail/emergency-contraception', 5),
('La anticoncepción de emergencia es más eficaz cuanto antes se tome después de una relación sin protección.', false,
 'Realidad. Su eficacia disminuye con el paso del tiempo. Puede tomarse en los días siguientes a la relación (según el tipo de pastilla), pero entre más pronto, mejor. No debe usarse como método habitual.',
 'Organización Mundial de la Salud. Anticoncepción de emergencia', 'https://www.who.int/es/news-room/fact-sheets/detail/emergency-contraception', 6),
('Orinar o lavarse después de la relación sexual evita el embarazo.', true,
 'Falso. Los espermatozoides llegan al útero en muy poco tiempo; orinar o hacer lavados vaginales no los elimina y los lavados pueden causar infecciones.',
 'Secretaría de Salud', null, 7),
('Las y los adolescentes tienen derecho a recibir orientación sobre salud sexual en los servicios públicos de salud.', false,
 'Realidad. La Ley General de los Derechos de Niñas, Niños y Adolescentes y la NOM-047-SSA2-2015 reconocen el derecho a recibir orientación y consejería en salud sexual y reproductiva de forma confidencial.',
 'LGDNNA, art. 50; NOM-047-SSA2-2015', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 8),
('El implante subdérmico y el DIU pueden ser usados por adolescentes.', false,
 'Realidad. Según los criterios médicos de la OMS, la edad por sí sola no es una razón para no usar métodos de larga duración. Son muy eficaces y reversibles. La elección debe hacerse con orientación de personal de salud.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 9),
('Hablar de sexualidad con las y los jóvenes hace que inicien su vida sexual antes.', true,
 'Falso. La evidencia internacional muestra que la educación integral en sexualidad no adelanta el inicio de las relaciones sexuales; ayuda a tomar decisiones más informadas y seguras.',
 'UNESCO. Orientaciones técnicas internacionales sobre educación en sexualidad', null, 10),
('Un embarazo en la adolescencia implica mayores riesgos para la salud de la madre y del bebé.', false,
 'Realidad. La OMS señala que las complicaciones del embarazo y el parto se encuentran entre las principales causas de muerte de adolescentes de 15 a 19 años en el mundo, y los bebés de madres adolescentes enfrentan mayores riesgos.',
 'Organización Mundial de la Salud. Embarazo en la adolescencia', 'https://www.who.int/es/news-room/fact-sheets/detail/adolescent-pregnancy', 11),
('Si aceptas tener relaciones por miedo a que tu pareja te deje, eso es consentimiento.', true,
 'Falso. El consentimiento debe ser libre. Si hay presión, chantaje, amenazas o miedo, no hay consentimiento real. Nadie tiene derecho a presionarte.',
 'NOM-046-SSA2-2005', null, 12),
('El consentimiento se puede retirar en cualquier momento, aunque antes se haya dicho que sí.', false,
 'Realidad. Una persona puede cambiar de opinión en cualquier momento y la otra debe detenerse. Aceptar una vez no obliga a aceptar siempre.',
 'NOM-046-SSA2-2005', null, 13),
('Una estudiante embarazada debe dejar la escuela.', true,
 'Falso. El embarazo no es motivo para abandonar ni ser expulsada de la escuela. El derecho a la educación está protegido por la Constitución y la LGDNNA.',
 'Ley General de los Derechos de Niñas, Niños y Adolescentes', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 14),
('Las pastillas anticonceptivas causan infertilidad permanente.', true,
 'Falso. Al suspender las pastillas, la fertilidad regresa. Ningún método hormonal temporal causa infertilidad permanente.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 15),
('Durante la menstruación no existe ninguna posibilidad de embarazo.', true,
 'Falso. La probabilidad es menor, pero existe: los ciclos pueden ser irregulares y los espermatozoides pueden sobrevivir varios días en el cuerpo.',
 'Secretaría de Salud', null, 16);

-- ---------------------------------------------------------------------
-- 3. Centros de salud reales de Villa Victoria (CLUES oficiales)
--    precision_ubicacion = 'exacta'  -> punto del establecimiento (OpenStreetMap)
--    precision_ubicacion = 'localidad' -> coordenada de la localidad (INEGI);
--                                         el domicilio exacto no está publicado.
-- ---------------------------------------------------------------------
insert into public.centros_salud (nombre, clues, tipo, institucion, direccion, localidad, codigo_postal, telefono, horario, servicios, servicio_amigable, latitud, longitud, precision_ubicacion, fuente_nombre, fuente_url) values
('Hospital Municipal Guadalupe Victoria (Bicentenario)', 'MCSSA008320', 'Hospital Integral (Comunitario)',
 'Secretaría de Salud del Estado de México (según registros 2018–2020)',
 'Av. Lázaro Cárdenas 25, col. Centro', 'Villa Victoria (cabecera municipal)', '50960', '726 251 6324',
 'Servicio Amigable: turno matutino, lunes a viernes (directorio 2018). Confirmar horarios por teléfono.',
 'Hospital comunitario. Servicio Amigable para adolescentes con orientación y métodos anticonceptivos: condón masculino y femenino, parche, implante subdérmico, hormonal oral e inyectable, DIU, DIU medicado y anticoncepción de emergencia (directorio 2018).',
 true, 19.440889, -99.996017, 'exacta',
 'Secretaría de Salud: Directorio de Servicios Amigables 2018 (Edo. Méx.) y Plan Maestro de Infraestructura (feb. 2020); ubicación: OpenStreetMap',
 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf'),
('Centro de Salud San Marcos de la Loma', 'MCSSA008443', 'Centro de Salud Rural de 2 núcleos básicos',
 'Secretaría de Salud del Estado de México (según registros 2018–2020)',
 'Domicilio conocido, San Marcos de la Loma', 'San Marcos de la Loma', null, null,
 'Servicio Amigable: turno matutino, lunes a viernes (directorio 2018).',
 'Consulta de primer nivel. Servicio Amigable para adolescentes con orientación y métodos anticonceptivos (condón, parche, implante, hormonales, DIU y anticoncepción de emergencia, según directorio 2018).',
 true, 19.501261, -99.959225, 'localidad',
 'Secretaría de Salud: Directorio de Servicios Amigables 2018 y PMI (feb. 2020); coordenadas de la localidad: INEGI',
 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf'),
('Centro de Salud Casas Coloradas', 'MCSSA008332', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Casas Coloradas (domicilio no publicado en la fuente)', 'Casas Coloradas', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.472296, -100.054965, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Los Cedros', 'MCSSA008344', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Los Cedros (domicilio no publicado en la fuente)', 'Los Cedros', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.502275, -99.985624, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Dolores Vaquerías', 'MCSSA008356', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Dolores Vaquerías (domicilio no publicado en la fuente)', 'Dolores Vaquerías', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.413123, -100.047426, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud El Hospital', 'MCSSA008361', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad El Hospital (San Antonio el Hospital) (domicilio no publicado en la fuente)', 'El Hospital (San Antonio el Hospital)', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.422762, -99.901259, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas de la localidad Ejido el Hospital: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Luis la Manzana', 'MCSSA008385', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Luis la Manzana (domicilio no publicado en la fuente)', 'San Luis la Manzana', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.335201, -99.938150, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Palizada', 'MCSSA008390', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Palizada (domicilio no publicado en la fuente)', 'Palizada', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.504648, -100.101545, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Agustín Canohillas', 'MCSSA008414', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Agustín Canohillas Segunda Sección (domicilio no publicado en la fuente)', 'San Agustín Canohillas Segunda Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.360613, -100.017438, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Diego Suchitepec', 'MCSSA008426', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Diego Suchitepec (domicilio no publicado en la fuente)', 'San Diego Suchitepec', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.527318, -100.027559, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Luis el Alto', 'MCSSA008431', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Luis el Alto (domicilio no publicado en la fuente)', 'San Luis el Alto', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.301470, -99.923917, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Santiago del Monte', 'MCSSA008455', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Santiago del Monte (domicilio no publicado en la fuente)', 'Santiago del Monte', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.400384, -99.945487, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Sitio Ejido', 'MCSSA008460', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Sitio Ejido (Lomas de Guadalupe) (domicilio no publicado en la fuente)', 'Sitio Ejido', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.456431, -99.902706, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Turcio', 'MCSSA008472', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Turcio Segunda Sección (domicilio no publicado en la fuente)', 'Turcio Segunda Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.366422, -99.960743, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Centro del Cerrillo', 'MCSSA008496', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Centro del Cerrillo (domicilio no publicado en la fuente)', 'Centro del Cerrillo', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.543931, -99.967437, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Agustín Altamirano', 'MCSSA008501', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Agustín Altamirano Primera Sección (domicilio no publicado en la fuente)', 'San Agustín Altamirano Primera Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.379237, -99.973023, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Antonio del Rincón', 'MCSSA008513', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Antonio del Rincón (domicilio no publicado en la fuente)', 'San Antonio del Rincón', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.548132, -100.000869, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf');

-- ---------------------------------------------------------------------
-- 4. Estadísticas (fuentes oficiales)
-- ---------------------------------------------------------------------
-- Fuentes:
--  F1 = INEGI. Estadísticas de natalidad 2022, conjunto de datos abiertos. Cálculo propio por
--       residencia habitual de la madre; nacimientos registrados en 2022.
--  F2 = INEGI. Estadística de Nacimientos Registrados (ENR) 2025. Reporte de resultados 38/26 (25/09/2026).
--  F3 = INEGI. Estadística de Nacimientos Registrados (ENR) 2024. Reporte de resultados.
--  F4 = CONAPO. Índice de marginación por municipio 2020.
--  F5 = IGECEM. Boletín de Estadísticas Vitales 2023 (datos de 2022).
--  F6 = Data México (Secretaría de Economía) con datos del Censo 2020 (INEGI) y CONEVAL 2020.
insert into public.estadisticas (grupo, indicador, etiqueta, ambito, territorio, anio, valor, unidad, fuente_nombre, fuente_url, nota, orden) values
-- Porcentaje de nacimientos de madres adolescentes (comparación territorial)
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 17.90, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '436 de 2,436 nacimientos registrados en 2022 cuya madre residía en Villa Victoria (3 de madres menores de 15 años y 433 de 15 a 19 años).', 1),
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Estado de México', 'estatal', 'Estado de México', 2022, 14.91, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '32,856 de 220,353 nacimientos registrados de madres residentes en el Estado de México.', 2),
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Nacional', 'nacional', 'México', 2022, 14.11, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '266,957 de 1,891,388 nacimientos registrados en 2022.', 3),

-- Nacimientos en Villa Victoria por edad de la madre (2022)
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', 'Menos de 15', 'municipal', 'Villa Victoria', 2022, 3, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '15 a 19', 'municipal', 'Villa Victoria', 2022, 433, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '20 a 24', 'municipal', 'Villa Victoria', 2022, 733, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '25 a 29', 'municipal', 'Villa Victoria', 2022, 620, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '30 a 34', 'municipal', 'Villa Victoria', 2022, 432, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '35 a 39', 'municipal', 'Villa Victoria', 2022, 163, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '40 y más', 'municipal', 'Villa Victoria', 2022, 45, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', 'No especificada', 'municipal', 'Villa Victoria', 2022, 7, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),

-- Escolaridad de las madres adolescentes (variable socioeconómica)
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Primaria o menos', 'municipal', 'Villa Victoria', 2022, 32.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Secundaria', 'municipal', 'Villa Victoria', 2022, 56.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Preparatoria', 'municipal', 'Villa Victoria', 2022, 10.6, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Profesional', 'municipal', 'Villa Victoria', 2022, 0.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Primaria o menos', 'estatal', 'Estado de México', 2022, 18.6, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Secundaria', 'estatal', 'Estado de México', 2022, 54.5, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Preparatoria', 'estatal', 'Estado de México', 2022, 24.9, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Profesional', 'estatal', 'Estado de México', 2022, 0.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),

-- Situación conyugal de las madres adolescentes
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'municipal', 'Villa Victoria', 2022, 83.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'municipal', 'Villa Victoria', 2022, 15.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'municipal', 'Villa Victoria', 2022, 0.7, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'estatal', 'Estado de México', 2022, 70.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'estatal', 'Estado de México', 2022, 22.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'estatal', 'Estado de México', 2022, 3.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'nacional', 'México', 2022, 63.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'nacional', 'México', 2022, 20.7, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'nacional', 'México', 2022, 4.4, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 9),

-- Madres adolescentes con segundo hijo o más
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 15.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', '66 de 436 nacimientos de madres adolescentes.', 1),
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Estado de México', 'estatal', 'Estado de México', 2022, 15.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Nacional', 'nacional', 'México', 2022, 16.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),

-- Tasa de nacimientos de madres de 10 a 17 años por entidad (2025)
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Chiapas', 'estatal', 'Chiapas', 2025, 18.5, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad con la tasa más alta.', 1),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Oaxaca', 'estatal', 'Oaxaca', 2025, 12.5, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 2),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Puebla', 'estatal', 'Puebla', 2025, 12.2, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 3),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Nacional', 'nacional', 'México', 2025, 9.6, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 4),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Estado de México', 'estatal', 'Estado de México', 2025, 8.1, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad de registro. 9,833 nacimientos de madres de 10 a 17 años.', 5),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Ciudad de México', 'estatal', 'Ciudad de México', 2025, 4.2, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad con la tasa más baja.', 6),

-- Evolución 2024–2025 (madres de 10 a 17 años)
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Estado de México 2024', 'estatal', 'Estado de México', 2024, 11002, 'nacimientos', 'INEGI. ENR 2024, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2025/enr/enr2024_RR.pdf', 'Tasa: 9.1 por cada mil mujeres de 10 a 17 años.', 1),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Estado de México 2025', 'estatal', 'Estado de México', 2025, 9833, 'nacimientos', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Tasa: 8.1 por cada mil mujeres de 10 a 17 años. 557 de madres de 10 a 14 años.', 2),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Nacional 2024', 'nacional', 'México', 2024, 89527, 'nacimientos', 'INEGI. ENR 2024', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2025/enr/enr2024_RR.pdf', 'Tasa: 10.1 por cada mil.', 3),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Nacional 2025', 'nacional', 'México', 2025, 85357, 'nacimientos', 'INEGI. ENR 2025', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Tasa: 9.6 por cada mil. 5,876 de madres de 10 a 14 años.', 4),

-- Distribución nacional por edad de la madre (2025)
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', 'Menor de 15', 'nacional', 'México', 2025, 0.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 1),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '15 a 19', 'nacional', 'México', 2025, 11.8, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 2),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '20 a 24', 'nacional', 'México', 2025, 22.3, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 3),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '25 a 29', 'nacional', 'México', 2025, 21.9, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 4),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '30 a 34', 'nacional', 'México', 2025, 17.0, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 5),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '35 a 39', 'nacional', 'México', 2025, 8.8, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 6),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '40 a 49', 'nacional', 'México', 2025, 2.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Suma de 40 a 44 (2.2 %) y 45 a 49 (0.2 %).', 7),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', 'No especificada', 'nacional', 'México', 2025, 15.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 8),

-- Tasa bruta de natalidad (2022)
('tasa_natalidad', 'Tasa bruta de natalidad (nacimientos por cada mil habitantes)', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 22.0, 'por cada mil habitantes', 'IGECEM. Boletín de Estadísticas Vitales 2023 (datos 2022)', 'https://igecem.edomex.gob.mx/sites/igecem.edomex.gob.mx/files/files/ArchivosPDF/Productos-Estadisticos/Indole-Demografica/BOLETIN-ESTADISTICAS-VITALES/Bolet%C3%ADn%20de%20Estadisticas%20Vitales%202023.pdf', 'Entre las cinco tasas más altas del estado. 2,380 nacimientos registrados en el municipio.', 1),
('tasa_natalidad', 'Tasa bruta de natalidad (nacimientos por cada mil habitantes)', 'Estado de México', 'estatal', 'Estado de México', 2022, 12.8, 'por cada mil habitantes', 'IGECEM. Boletín de Estadísticas Vitales 2023 (datos 2022)', 'https://igecem.edomex.gob.mx/sites/igecem.edomex.gob.mx/files/files/ArchivosPDF/Productos-Estadisticos/Indole-Demografica/BOLETIN-ESTADISTICAS-VITALES/Bolet%C3%ADn%20de%20Estadisticas%20Vitales%202023.pdf', '217,862 nacimientos registrados en la entidad.', 2),

-- Variables socioeconómicas y geográficas de Villa Victoria
('vv_socioeconomico', 'Población total', 'Población', 'municipal', 'Villa Victoria', 2020, 108196, 'habitantes', 'INEGI. Censo de Población y Vivienda 2020 (vía CONAPO / Data México)', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', '55,057 mujeres y 53,139 hombres.', 1),
('vv_socioeconomico', 'Índice de marginación (grado ALTO; lugar 2 de 125 municipios del estado)', 'Índice de marginación', 'municipal', 'Villa Victoria', 2020, 50.42, 'índice (grado Alto)', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', 'Lugar 395 en el contexto nacional.', 2),
('vv_socioeconomico', 'Población que vive en localidades de menos de 5,000 habitantes', 'Población rural', 'municipal', 'Villa Victoria', 2020, 100, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 3),
('vv_socioeconomico', 'Población de 15 años o más sin educación básica', 'Sin educación básica', 'municipal', 'Villa Victoria', 2020, 55.25, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 4),
('vv_socioeconomico', 'Población de 15 años o más analfabeta', 'Analfabetismo', 'municipal', 'Villa Victoria', 2020, 11.06, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 5),
('vv_socioeconomico', 'Población ocupada con ingresos de hasta 2 salarios mínimos', 'Ingresos bajos', 'municipal', 'Villa Victoria', 2020, 67.73, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 6),
('vv_socioeconomico', 'Viviendas particulares con hacinamiento', 'Hacinamiento', 'municipal', 'Villa Victoria', 2020, 34.58, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 7),
('vv_socioeconomico', 'Población en pobreza extrema', 'Pobreza extrema', 'municipal', 'Villa Victoria', 2020, 23.7, '%', 'Data México con datos de CONEVAL 2020', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', 'Población en pobreza moderada: 48.2 %.', 8),
('vv_socioeconomico', 'Población de 3 años o más que habla alguna lengua indígena', 'Lengua indígena', 'municipal', 'Villa Victoria', 2020, 2.01, '%', 'INEGI. Censo 2020 (vía Data México)', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', 'Principalmente mazahua (2,017 personas).', 9);

-- ---------------------------------------------------------------------
-- 5. Cuestionarios, preguntas y opciones
-- ---------------------------------------------------------------------
insert into public.cuestionarios (titulo, descripcion, tema) values
('Prevención del embarazo adolescente', 'Comprueba lo que sabes sobre métodos anticonceptivos, doble protección y anticoncepción de emergencia.', 'Prevención'),
('Derechos sexuales y consentimiento', 'Evalúa tus conocimientos sobre derechos sexuales y reproductivos, consentimiento y acceso a servicios de salud.', 'Derechos'),
('Proyecto de vida, impacto y redes de apoyo', 'Reflexiona sobre el impacto del embarazo temprano, la continuidad educativa y las redes de apoyo en Villa Victoria.', 'Impacto');

-- Función auxiliar temporal para cargar preguntas con sus opciones
create or replace function pg_temp.agregar_pregunta(p_cuest bigint, p_orden int, p_enunciado text, p_explicacion text,
                                                    p_opciones text[], p_correcta int)
returns void language plpgsql as $$
declare v_id bigint; i int;
begin
  insert into public.preguntas (cuestionario_id, enunciado, explicacion, orden)
  values (p_cuest, p_enunciado, p_explicacion, p_orden) returning id into v_id;
  for i in 1 .. array_length(p_opciones, 1) loop
    insert into public.opciones_respuesta (pregunta_id, texto, es_correcta, orden)
    values (v_id, p_opciones[i], i = p_correcta, i);
  end loop;
end $$;

-- Cuestionario 1: Prevención
select pg_temp.agregar_pregunta(1, 1, '¿Cuál es el único método que protege al mismo tiempo contra el embarazo y la mayoría de las infecciones de transmisión sexual?',
  'El condón (masculino o femenino) es el único método con doble protección. Por eso se recomienda usarlo siempre, incluso junto con otro método.',
  array['Las pastillas anticonceptivas', 'El condón', 'El implante subdérmico', 'El retiro o coito interrumpido'], 2);
select pg_temp.agregar_pregunta(1, 2, '¿Es posible un embarazo en la primera relación sexual sin protección?',
  'Sí. El embarazo puede ocurrir desde la primera relación con penetración si hay ovulación. No hay protección por ser "la primera vez".',
  array['No, nunca', 'Sólo si la mujer es mayor de 18 años', 'Sí, puede ocurrir', 'Sólo si hay menstruación'], 3);
select pg_temp.agregar_pregunta(1, 3, '¿Cómo actúa principalmente la anticoncepción de emergencia?',
  'Actúa sobre todo impidiendo o retrasando la ovulación. No interrumpe un embarazo ya establecido y es más eficaz cuanto antes se tome.',
  array['Interrumpe un embarazo ya establecido', 'Impide o retrasa la ovulación', 'Protege contra el VIH', 'Funciona como método de uso diario'], 2);
select pg_temp.agregar_pregunta(1, 4, '¿Qué ocurre si se usan dos condones al mismo tiempo?',
  'Aumenta la fricción y el riesgo de ruptura. Lo correcto es usar un solo condón, bien colocado, desde el inicio hasta el final.',
  array['Protegen el doble', 'Aumenta el riesgo de que se rompan', 'Es la recomendación médica', 'No hay ninguna diferencia'], 2);
select pg_temp.agregar_pregunta(1, 5, '¿Qué es la "doble protección"?',
  'Es usar condón junto con otro método anticonceptivo (por ejemplo implante o pastillas) para reducir al mínimo el riesgo de embarazo y de ITS.',
  array['Usar condón más otro método anticonceptivo', 'Usar dos condones', 'Tomar dos pastillas de emergencia', 'Orinar después de la relación'], 1);
select pg_temp.agregar_pregunta(1, 6, '¿Dónde pueden las y los adolescentes de Villa Victoria obtener orientación y métodos anticonceptivos gratuitos?',
  'En los Servicios Amigables de la Secretaría de Salud. El directorio oficial 2018 los ubica en el Hospital Municipal Guadalupe Victoria y en el Centro de Salud San Marcos de la Loma.',
  array['Sólo en farmacias privadas', 'En los Servicios Amigables de las unidades de salud públicas', 'Sólo con permiso escrito de un juez', 'En ningún lugar'], 2);

-- Cuestionario 2: Derechos y consentimiento
select pg_temp.agregar_pregunta(2, 1, '¿Cuál de las siguientes situaciones SÍ es consentimiento?',
  'El consentimiento debe ser libre, informado y entusiasta. Si hay presión, miedo o alcohol, no hay consentimiento válido.',
  array['Aceptar por miedo a que la pareja se enoje', 'Un "sí" libre y claro de ambas personas', 'No decir nada', 'Aceptar después de beber alcohol en exceso'], 2);
select pg_temp.agregar_pregunta(2, 2, '¿Se puede retirar el consentimiento después de haber dicho que sí?',
  'Sí. El consentimiento es reversible: cualquier persona puede cambiar de opinión en cualquier momento y la otra debe detenerse.',
  array['No, una vez que se acepta ya no se puede cambiar', 'Sí, en cualquier momento', 'Sólo si hay un testigo', 'Sólo si la pareja está de acuerdo'], 2);
select pg_temp.agregar_pregunta(2, 3, '¿Qué ley mexicana obliga a las autoridades a prevenir el embarazo de niñas y adolescentes y a brindar orientación sobre salud sexual?',
  'La Ley General de los Derechos de Niñas, Niños y Adolescentes (artículo 50) incluye estas obligaciones.',
  array['Ley Federal del Trabajo', 'Ley General de los Derechos de Niñas, Niños y Adolescentes', 'Código de Comercio', 'Ley de Tránsito'], 2);
select pg_temp.agregar_pregunta(2, 4, '¿Qué Norma Oficial Mexicana regula la atención a la salud de personas de 10 a 19 años?',
  'La NOM-047-SSA2-2015 establece los criterios de atención integral a la salud del grupo de 10 a 19 años.',
  array['NOM-047-SSA2-2015', 'NOM-001-SEDE-2012', 'NOM-035-STPS-2018', 'NOM-051-SCFI-2010'], 1);
select pg_temp.agregar_pregunta(2, 5, 'Una estudiante queda embarazada. Según sus derechos, ¿qué debe pasar con sus estudios?',
  'Tiene derecho a continuar sus estudios sin discriminación. Ninguna escuela puede expulsarla por estar embarazada.',
  array['Debe dejar la escuela', 'Puede continuar estudiando sin discriminación', 'Sólo puede estudiar en línea', 'Necesita permiso del municipio'], 2);
select pg_temp.agregar_pregunta(2, 6, 'Si alguien sufre violencia sexual, ¿qué derecho le garantiza la NOM-046-SSA2-2005?',
  'Atención médica y psicológica inmediata, anticoncepción de emergencia y profilaxis de ITS, además de orientación sobre sus derechos.',
  array['Ninguno, debe esperar una cita', 'Atención médica urgente y anticoncepción de emergencia', 'Sólo atención si presenta una denuncia', 'Atención sólo con un tutor presente'], 2);

-- Cuestionario 3: Impacto, proyecto de vida y redes de apoyo
select pg_temp.agregar_pregunta(3, 1, 'Según el cálculo con microdatos del INEGI (2022), ¿qué porcentaje de los nacimientos de madres residentes en Villa Victoria fue de madres menores de 20 años?',
  'Fue 17.9 % (436 de 2,436), por arriba del promedio estatal (14.9 %) y nacional (14.1 %).',
  array['5.2 %', '17.9 %', '45.0 %', '1.0 %'], 2);
select pg_temp.agregar_pregunta(3, 2, '¿Qué grado de marginación tiene Villa Victoria según CONAPO (2020)?',
  'Grado Alto; ocupa el lugar 2 de los 125 municipios del Estado de México. La marginación es una de las variables socioeconómicas asociadas al embarazo adolescente.',
  array['Muy bajo', 'Bajo', 'Medio', 'Alto'], 4);
select pg_temp.agregar_pregunta(3, 3, '¿Qué es un proyecto de vida?',
  'Es el plan personal con metas (estudio, trabajo, familia) y los pasos para lograrlas. Ayuda a tomar decisiones conscientes sobre la sexualidad.',
  array['Un trámite escolar obligatorio', 'El plan personal de metas y los pasos para lograrlas', 'Un documento del registro civil', 'Una materia optativa'], 2);
select pg_temp.agregar_pregunta(3, 4, '¿Qué número puedes llamar las 24 horas, gratis, si atraviesas una crisis emocional?',
  'La Línea de la Vida, 800 911 2000, atiende las 24 horas temas de salud mental y adicciones. En emergencias, llama al 911.',
  array['800 911 2000 (Línea de la Vida)', '01 800 000 0000', '070', '123'], 1);
select pg_temp.agregar_pregunta(3, 5, '¿Quién es responsable de la prevención del embarazo y de la crianza?',
  'La responsabilidad es compartida entre ambas personas. Los hombres adolescentes también pueden acudir a Servicios Amigables.',
  array['Sólo la mujer', 'Sólo la familia de la mujer', 'Ambas personas de forma compartida', 'Sólo la escuela'], 3);
select pg_temp.agregar_pregunta(3, 6, '¿Cuál de estos elementos forma parte de una red de apoyo?',
  'Una red de apoyo incluye familia y amistades de confianza, la escuela (orientación educativa), servicios de salud y líneas de ayuda.',
  array['Orientación educativa del plantel', 'Desconocidos en redes sociales', 'Anuncios publicitarios', 'Ninguno'], 1);

-- ---------------------------------------------------------------------
-- 6. Base de conocimiento del chat de orientación (asistente por reglas)
--    Las palabras clave se comparan sin acentos y en minúsculas.
-- ---------------------------------------------------------------------
insert into public.chat_respuestas (categoria, palabras_clave, respuesta, requiere_profesional, prioridad) values
('crisis_emocional', array['suicid','matarme','quitarme la vida','no quiero vivir','hacerme dano','cortarme','me quiero morir','ya no puedo mas'],
 'Lo que sientes es importante y no tienes que enfrentarlo a solas. Por favor, comunícate AHORA con la Línea de la Vida: 800 911 2000 (gratuita, las 24 horas). Si estás en peligro inmediato, llama al 911 o pide a una persona adulta de confianza que te acompañe a urgencias del hospital más cercano.',
 true, 100),
('violencia_abuso', array['abuso','abusaron','violacion','violaron','me obligo','me obligaron','me forzo','me toco sin','acoso','me golpea','violencia','me amenaza'],
 'Lamento mucho lo que estás viviendo. Nada de esto es tu culpa. Si estás en peligro, llama al 911. Si ocurrió una agresión sexual, acude cuanto antes a una unidad de salud: la NOM-046 te garantiza atención médica urgente, anticoncepción de emergencia y prevención de infecciones. También puedes hablar con orientación educativa o una persona adulta de confianza.',
 true, 90),
('sintomas_medicos', array['me duele','dolor','sangrado','sangro','flujo','comezon','ardor','fiebre','llaga','sintoma','granos'],
 'No puedo dar diagnósticos médicos. Esos síntomas deben revisarse con personal de salud. Acude a un Servicio Amigable o a la unidad de salud más cercana; la consulta es confidencial. Si el dolor o sangrado es intenso, ve a urgencias o llama al 911.',
 true, 80),
('posible_embarazo', array['embarazada','embarazo','retraso','no me baja','atraso','prueba de embarazo','voy a ser mama','voy a ser papa','estoy esperando'],
 'Si crees que podría haber un embarazo, lo más importante es confirmarlo y recibir orientación sin juicios. Puedes hacer una prueba de embarazo (se recomienda a partir del primer día de retraso) y acudir a un Servicio Amigable o centro de salud, donde te orientarán sobre tus opciones y tu salud. Hablar con una persona adulta de confianza también puede ayudarte. Tienes derecho a seguir estudiando.',
 true, 70),
('anticoncepcion_emergencia', array['pastilla del dia siguiente','emergencia','se rompio el condon','se rompio','sin proteccion','sin condon','no nos cuidamos'],
 'La anticoncepción de emergencia puede usarse después de una relación sin protección o si el condón se rompió. Es más eficaz cuanto antes se tome. Actúa impidiendo o retrasando la ovulación; no es abortiva. En los Servicios Amigables te la pueden proporcionar sin costo. Recuerda que no protege contra infecciones de transmisión sexual.',
 true, 60),
('its_vih', array['its','ets','vih','sida','infeccion','herpes','papiloma','vph','sifilis','gonorrea','clamidia'],
 'Las infecciones de transmisión sexual (ITS) se previenen usando condón en cada relación. Muchas no presentan síntomas, por eso es importante hacerse pruebas si hubo riesgo. En las unidades de salud públicas puedes recibir orientación y pruebas de forma confidencial.',
 false, 50),
('consentimiento', array['consentimiento','presion','presiona','no quiero','obligar','insiste','chantaje'],
 'Nadie tiene derecho a presionarte. El consentimiento debe ser libre, informado y lo puedes retirar en cualquier momento. Si alguien te chantajea o insiste después de un "no", eso no es amor ni respeto. Habla con alguien de confianza; si te sientes en peligro, llama al 911.',
 false, 45),
('anticonceptivos', array['anticonceptivo','metodo','metodos','pastilla','pastillas','implante','diu','inyeccion','parche','cuidarme','cuidarnos'],
 'Existen varios métodos anticonceptivos seguros: condón (masculino y femenino), pastillas, inyecciones, parche, implante subdérmico y DIU. Los de larga duración (implante y DIU) son muy eficaces y pueden usarse en la adolescencia. La mejor opción es la "doble protección": condón + otro método. En un Servicio Amigable te ayudan a elegir, gratis y de forma confidencial.',
 false, 40),
('condon', array['condon','condones','preservativo'],
 'El condón es el único método que protege contra el embarazo y la mayoría de las ITS. Revisa la fecha de caducidad, ábrelo con los dedos (no con los dientes), colócalo desde el inicio y usa uno solo. Puedes obtener condones gratis en los Servicios Amigables y centros de salud.',
 false, 35),
('centros_salud', array['donde','centro de salud','clinica','hospital','servicio amigable','doctor','doctora','medico','consulta','atender'],
 'En Villa Victoria, el directorio oficial registra Servicio Amigable para adolescentes en el Hospital Municipal Guadalupe Victoria (Av. Lázaro Cárdenas 25, Centro; tel. 726 251 6324) y en el Centro de Salud San Marcos de la Loma. Hay además centros de salud rurales en varias localidades. Consulta el mapa "Centros de salud" de este sitio para ver cómo llegar.',
 false, 30),
('derechos', array['derecho','derechos','ley','confidencial','me pueden negar','necesito permiso','mis papas tienen que'],
 'Tienes derecho a recibir información y orientación sobre salud sexual y reproductiva de forma confidencial y sin discriminación (Ley General de los Derechos de Niñas, Niños y Adolescentes y NOM-047-SSA2-2015). Revisa la sección "Derechos" de este sitio para conocerlos todos.',
 false, 25),
('escuela_proyecto', array['escuela','estudiar','estudios','dejar la escuela','proyecto de vida','beca','carrera','trabajo'],
 'Un embarazo no te quita el derecho a estudiar. Habla con orientación educativa de tu plantel sobre opciones y becas. Pensar en tu proyecto de vida te ayuda a decidir cuándo y cómo quieres vivir cada etapa. Revisa la sección "Impacto" para más información.',
 false, 20),
('familia', array['papas','padres','mama','papa','familia','contarle','decirle'],
 'Hablar con tu familia puede dar miedo, pero suele ser un apoyo importante. Elige un momento tranquilo, piensa qué quieres decir y, si lo necesitas, pide a otra persona adulta de confianza (docente, orientador u orientadora) que te acompañe.',
 false, 15),
('primera_vez', array['primera vez','virgen','virginidad','estoy listo','estoy lista','cuando empezar'],
 'No hay una edad "correcta": la decisión de iniciar tu vida sexual es tuya y debe ser libre, sin presiones. Pregúntate si es lo que realmente quieres, si confías en la otra persona y si cuentan con protección (condón). Esperar también es una decisión válida.',
 false, 12),
('menstruacion', array['menstruacion','regla','periodo','ciclo','ovulacion','dias fertiles'],
 'El ciclo menstrual puede ser irregular, sobre todo en la adolescencia. Calcular "días seguros" no es un método confiable para evitar un embarazo. Si tienes dudas sobre tu ciclo o dolores fuertes, consulta en una unidad de salud.',
 false, 10),
('pareja', array['novio','novia','pareja','celos','celoso','celosa','revisa mi celular'],
 'Una relación sana se basa en respeto, confianza y libertad. Los celos excesivos, revisar tu celular o controlar con quién hablas son señales de violencia. Si te sientes incómodo o incómoda, habla con alguien de confianza.',
 false, 8),
('privacidad', array['anonimo','anonima','guardan','privacidad','me van a ver','datos'],
 'Este chat no te pide tu nombre y no guarda el texto de tus mensajes: sólo se registra, de forma anónima, el tema general de la consulta para fines estadísticos. Evita escribir datos personales como tu nombre, dirección o teléfono.',
 false, 5),
('saludo', array['hola','buenas','buen dia','buenos dias','buenas tardes','buenas noches','que tal','hey'],
 '¡Hola! Soy el asistente de orientación de EducSex Villa Victoria. Puedes preguntarme sobre métodos anticonceptivos, prevención del embarazo, consentimiento, derechos o dónde recibir atención. No necesitas dar tu nombre.',
 false, 1),
('despedida', array['gracias','adios','bye','hasta luego','nos vemos'],
 '¡Gracias por escribir! Recuerda que puedes acudir a un Servicio Amigable cuando lo necesites. En emergencias: 911. Línea de la Vida: 800 911 2000.',
 false, 0);

-- Fin de seed.sql
