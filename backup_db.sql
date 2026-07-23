--
-- PostgreSQL database dump
--

\restrict OPx1txiNJCERunZR1nMdSzaAOOUWs2GvvyBSPrYHDIYM21TQFgdh22B2yWsBigw

-- Dumped from database version 16.14 (Ubuntu 16.14-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.14 (Ubuntu 16.14-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO postgres;

--
-- Name: announcement_reads; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.announcement_reads (
    id integer NOT NULL,
    user_id integer NOT NULL,
    announcement_id integer NOT NULL,
    read_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.announcement_reads OWNER TO postgres;

--
-- Name: announcement_reads_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.announcement_reads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcement_reads_id_seq OWNER TO postgres;

--
-- Name: announcement_reads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.announcement_reads_id_seq OWNED BY public.announcement_reads.id;


--
-- Name: announcement_target_users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.announcement_target_users (
    id integer NOT NULL,
    announcement_id integer NOT NULL,
    user_id integer NOT NULL
);


ALTER TABLE public.announcement_target_users OWNER TO postgres;

--
-- Name: announcement_target_users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.announcement_target_users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcement_target_users_id_seq OWNER TO postgres;

--
-- Name: announcement_target_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.announcement_target_users_id_seq OWNED BY public.announcement_target_users.id;


--
-- Name: announcements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.announcements (
    announcement_id integer NOT NULL,
    author_id integer NOT NULL,
    title character varying(200) NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone,
    announcement_type character varying(20) NOT NULL,
    priority character varying(10) NOT NULL,
    target_type character varying(20) NOT NULL,
    target_course_id character varying(10),
    target_department character varying(100),
    target_year integer,
    target_student_id integer,
    target_role character varying(10)
);


ALTER TABLE public.announcements OWNER TO postgres;

--
-- Name: announcements_announcement_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.announcements_announcement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcements_announcement_id_seq OWNER TO postgres;

--
-- Name: announcements_announcement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.announcements_announcement_id_seq OWNED BY public.announcements.announcement_id;


--
-- Name: assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.assignments (
    assignment_id integer NOT NULL,
    material_id character varying(10) NOT NULL,
    author_id integer NOT NULL,
    title character varying(200) NOT NULL,
    description text,
    file_path character varying(500),
    link_url character varying(500),
    file_type character varying(20),
    deadline timestamp without time zone NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone,
    announcement_id integer,
    text_content text
);


ALTER TABLE public.assignments OWNER TO postgres;

--
-- Name: assignments_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.assignments_assignment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.assignments_assignment_id_seq OWNER TO postgres;

--
-- Name: assignments_assignment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.assignments_assignment_id_seq OWNED BY public.assignments.assignment_id;


--
-- Name: chat_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chat_history (
    chat_id integer NOT NULL,
    sender_id integer NOT NULL,
    receiver_id integer NOT NULL,
    message text,
    sent_at timestamp without time zone DEFAULT now() NOT NULL,
    file_url character varying(500),
    file_name character varying(255),
    file_size_bytes integer,
    voice_duration_seconds integer,
    status character varying(10) NOT NULL,
    content_type character varying(20) NOT NULL,
    is_deleted boolean NOT NULL,
    edited_at timestamp without time zone,
    reply_to_id integer
);


ALTER TABLE public.chat_history OWNER TO postgres;

--
-- Name: chat_history_chat_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.chat_history_chat_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.chat_history_chat_id_seq OWNER TO postgres;

--
-- Name: chat_history_chat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.chat_history_chat_id_seq OWNED BY public.chat_history.chat_id;


--
-- Name: material; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material (
    material_id character varying(10) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    duration integer NOT NULL
);


ALTER TABLE public.material OWNER TO postgres;

--
-- Name: material_files; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material_files (
    file_id integer NOT NULL,
    material_id character varying(10),
    author_id integer NOT NULL,
    title character varying(200) NOT NULL,
    description text,
    file_type character varying(20) NOT NULL,
    file_path character varying(500),
    link_url character varying(500),
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone,
    announcement_id integer,
    text_content text,
    file_size bigint
);


ALTER TABLE public.material_files OWNER TO postgres;

--
-- Name: material_files_file_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.material_files_file_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.material_files_file_id_seq OWNER TO postgres;

--
-- Name: material_files_file_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.material_files_file_id_seq OWNED BY public.material_files.file_id;


--
-- Name: material_material_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.material_material_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.material_material_id_seq OWNER TO postgres;

--
-- Name: material_material_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.material_material_id_seq OWNED BY public.material.material_id;


--
-- Name: material_student; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material_student (
    id integer NOT NULL,
    material_id character varying(10) NOT NULL,
    user_id integer NOT NULL
);


ALTER TABLE public.material_student OWNER TO postgres;

--
-- Name: material_student_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.material_student_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.material_student_id_seq OWNER TO postgres;

--
-- Name: material_student_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.material_student_id_seq OWNED BY public.material_student.id;


--
-- Name: material_teacher; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material_teacher (
    id integer NOT NULL,
    material_id character varying(10) NOT NULL,
    user_id integer NOT NULL
);


ALTER TABLE public.material_teacher OWNER TO postgres;

--
-- Name: material_teacher_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.material_teacher_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.material_teacher_id_seq OWNER TO postgres;

--
-- Name: material_teacher_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.material_teacher_id_seq OWNED BY public.material_teacher.id;


--
-- Name: pinned_conversations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pinned_conversations (
    id integer NOT NULL,
    user_id integer NOT NULL,
    partner_id integer NOT NULL,
    pinned_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.pinned_conversations OWNER TO postgres;

--
-- Name: pinned_conversations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pinned_conversations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pinned_conversations_id_seq OWNER TO postgres;

--
-- Name: pinned_conversations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pinned_conversations_id_seq OWNED BY public.pinned_conversations.id;


--
-- Name: user_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_type (
    code character varying(5) NOT NULL,
    description character varying(50) NOT NULL
);


ALTER TABLE public.user_type OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    uni_code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    level integer NOT NULL,
    type_code character varying(5) NOT NULL,
    department character varying(100),
    current_password boolean DEFAULT true NOT NULL,
    last_seen timestamp with time zone
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: announcement_reads id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads ALTER COLUMN id SET DEFAULT nextval('public.announcement_reads_id_seq'::regclass);


--
-- Name: announcement_target_users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_target_users ALTER COLUMN id SET DEFAULT nextval('public.announcement_target_users_id_seq'::regclass);


--
-- Name: announcements announcement_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements ALTER COLUMN announcement_id SET DEFAULT nextval('public.announcements_announcement_id_seq'::regclass);


--
-- Name: assignments assignment_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments ALTER COLUMN assignment_id SET DEFAULT nextval('public.assignments_assignment_id_seq'::regclass);


--
-- Name: chat_history chat_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_history ALTER COLUMN chat_id SET DEFAULT nextval('public.chat_history_chat_id_seq'::regclass);


--
-- Name: material material_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material ALTER COLUMN material_id SET DEFAULT nextval('public.material_material_id_seq'::regclass);


--
-- Name: material_files file_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_files ALTER COLUMN file_id SET DEFAULT nextval('public.material_files_file_id_seq'::regclass);


--
-- Name: material_student id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_student ALTER COLUMN id SET DEFAULT nextval('public.material_student_id_seq'::regclass);


--
-- Name: material_teacher id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_teacher ALTER COLUMN id SET DEFAULT nextval('public.material_teacher_id_seq'::regclass);


--
-- Name: pinned_conversations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pinned_conversations ALTER COLUMN id SET DEFAULT nextval('public.pinned_conversations_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alembic_version (version_num) FROM stdin;
d25ea49a9110
\.


--
-- Data for Name: announcement_reads; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.announcement_reads (id, user_id, announcement_id, read_at) FROM stdin;
\.


--
-- Data for Name: announcement_target_users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.announcement_target_users (id, announcement_id, user_id) FROM stdin;
\.


--
-- Data for Name: announcements; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.announcements (announcement_id, author_id, title, content, created_at, updated_at, announcement_type, priority, target_type, target_course_id, target_department, target_year, target_student_id, target_role) FROM stdin;
\.


--
-- Data for Name: assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.assignments (assignment_id, material_id, author_id, title, description, file_path, link_url, file_type, deadline, created_at, updated_at, announcement_id, text_content) FROM stdin;
\.


--
-- Data for Name: chat_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chat_history (chat_id, sender_id, receiver_id, message, sent_at, file_url, file_name, file_size_bytes, voice_duration_seconds, status, content_type, is_deleted, edited_at, reply_to_id) FROM stdin;
\.


--
-- Data for Name: material; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.material (material_id, name, description, duration) FROM stdin;
AI201	Introduction to Artificial Intelligence	Overview of AI concepts including search	3
AI301	Machine Learning	Supervised and unsupervised learning algorithms	3
AI302	Natural Language Processing	Computational techniques for processing and understanding human language	3
AI303	Speech Recognition	Algorithms and models for automatic recognition and processing of spoken language	3
AI304	Computer vision	Techniques for enabling computers to interpret and understand visual information from images and video	3
AI305	Pattern Recognition	Statistical and neural approaches for classifying and recognizing patterns in data	3
AI306	Computational Perception	Computational models of sensory perception including vision	3
AI314	Artificial Intelligence in Games	Application of AI techniques in game design including pathfinding	3
AI401	Intelligent Algorithms	Advanced AI optimization techniques including genetic algorithms	3
AI402	Computational Cognitive Systems	Computational models of human cognition including memory	3
AI403	Deep Learning	Neural network architectures including CNNs	3
AI404	Graduation Project 1	First phase of the graduation project involving problem definition	3
AI405	Multi Agent Systems	Design and analysis of systems with multiple interacting intelligent agents	3
AI406	AI Applications	Practical applications of artificial intelligence in real-world domains and industries	3
AI407	Graduation Project 2	Second phase of the graduation project involving implementation	3
CB301	Computer Networks	Fundamentals of networking including protocols	3
CB302	Computer Architecture	Organization and design of computer systems including processors	3
CB303	Cryptography	Mathematical foundations and algorithms for encrypting and securing data communications	3
CB304	Introduction to Cyber-Security	Overview of cybersecurity principles	3
CB305	Network Security	Techniques and protocols for securing network infrastructure against attacks and intrusions	3
CB306	Software Security	Methods for developing secure software and identifying and mitigating code-level vulnerabilities	3
CB307	Introduction to Cyber Attacks	Study of common cyber attack techniques	3
CB308	Real-Time Auditing & Defense	Continuous monitoring	3
CB309	Hardware Security	Security mechanisms and vulnerabilities in hardware components and embedded systems	3
CB310	Usable Security	Design of security systems that are both effective and user-friendly	3
CB311	Blockchain & Cryptocurrencies	Distributed ledger technology	3
CB312	Cyber Security for Internet of Things	Security challenges and solutions specific to IoT devices and networks	3
CB313	Reverse Engineering & Disassemblers	Techniques for analyzing compiled software to understand its structure and behavior	3
CB314	Threat Detection and Mitigation	Methods for identifying	3
CB401	Cyber Attack Countermeasures	Defensive techniques and technologies for countering and responding to cyber attacks	3
CB402	Digital Forensics	Investigation techniques for collecting	3
CB403	Advanced Cryptography	Advanced cryptographic protocols	3
CB404	Ethical Hacking	Authorized penetration testing methodologies to identify security weaknesses in systems and networks	3
CB405	Penetration Testing & Vulnerabilities Discovery	Systematic testing of systems to discover and document security vulnerabilities	3
CB406	Graduation Project 1	First phase of cybersecurity graduation project covering threat modeling and solution design	3
CB407	Graduation Project 2	Second phase of cybersecurity graduation project covering implementation and security evaluation	3
CB408	Firewalls and Web Application Firewall	Configuration and management of firewalls and WAFs to protect network and web applications	3
CB409	Cybercrime Investigator	Legal and technical aspects of investigating cybercrime and preparing digital evidence for prosecution	3
CB410	Cryptanalysis	Techniques for breaking or weakening cryptographic systems and analyzing cipher strengths	3
CB411	Selected topic in Networks-1	Advanced topics in computer networks and emerging networking technologies	3
CB412	Selected topic in Networks-2	Further advanced topics in networking with focus on security and performance	3
CB413	Computer Networks Defense	Strategies and technologies for defending computer networks against attacks and unauthorized access	3
CS101	Introduction to Computers Science	Foundational concepts in computer science including hardware	3
CS102	Structured programming	Fundamentals of structured programming using procedural techniques	3
CS103	Discrete Structure	Mathematical foundations for computer science including logic	3
CS201	Object oriented Programming	Principles of OOP including classes	3
CS202	Signal and System	Analysis of continuous and discrete signals and systems using mathematical and engineering methods	3
CS203	Data Structure	Study of fundamental data structures including arrays	3
CS204	Operating Systems	Concepts of operating systems including processes	3
CS205	Algorithms	Design and analysis of algorithms including sorting	3
CS302	Computer Architecture and Organization	Study of computer hardware organization	3
CS307	Computer Graphics	Techniques and algorithms for generating, manipulating, and rendering 2D and 3D visual content using computational methods.	3
CS309	Embedded Systems	Design and programming of embedded systems with focus on hardware-software integration	3
CS402	Theory of Computation	Formal languages	3
DS301	Data Mining & Big Data analysis	Techniques for extracting knowledge from large datasets including clustering	3
DS302	Fundamental of Data Science	Core concepts of data science including data wrangling	3
DS303	Exploratory Data Analysis	Statistical and visual methods for exploring and summarizing datasets to uncover patterns and insights	3
DS304	Data Visualization	Principles and tools for creating effective visual representations of data	3
DS305	Fundamental of Simulation	Mathematical modeling and simulation techniques for analyzing complex systems	3
DS306	Advanced Database Systems	Advanced topics in databases including distributed databases	3
DS307	Cloud computing	Concepts and services of cloud computing including deployment models	3
DS401	Feature Engineering	Techniques for transforming raw data into informative features for machine learning models	3
DS402	Advanced Machine Learning	Advanced machine learning techniques including ensemble methods	3
DS403	Applied data Science	Practical application of data science methods to real-world problems and datasets	3
DS404	Social Media Analytics	Analysis of social media data to extract insights about behavior	3
DS405	Integrated Systems and Big Data Analytics	Integration of big data technologies for end-to-end analytics pipelines and enterprise data systems	3
DS406	Graduation Project 1	First phase of data science graduation project covering problem formulation and data collection	3
DS407	Graduation Project 2	Second phase of data science graduation project covering modeling	3
ELC101	Electronics	Basic electronic components	3
ELC201	Logic Design	Boolean algebra	3
HM001	English language 1	Introduction to English language skills including reading	2
HM002	English language 2	Continuation of English language development with focus on academic writing and communication	2
HM003	Human Rights & anticorruption	Study of human rights principles and anti-corruption frameworks in society and professional contexts	2
HM004	Russian language 1	Introduction to the Russian language including basic grammar	2
HM005	Russian language 2	Continuation of Russian language studies with focus on intermediate grammar and communication	2
IS101	Fundamentals of Information Systems	Introduction to information systems concepts	3
IS201	Database Systems	Principles of database design	3
IS202	System Analysis and Design	Methods and techniques for analyzing	3
IS306	Internet of Things	Concepts and applications of IoT including sensors	3
MTH101	Mathematics 1	Foundations of calculus including limits	3
MTH102	Linear Algebra	Vectors	3
MTH103	Mathematics 2	Advanced calculus topics including multivariable calculus	3
MTH104	Probability and Statistics 1	Introduction to probability theory	3
PH101	Physics	Fundamental principles of physics including mechanics	3
STA301	Operations Research	Mathematical optimization techniques including linear programming	3
SW201	Software Engineering	Principles of software development lifecycle	3
SW301	Software Requirements Engineering	Techniques for eliciting	3
SW302	Web Engineering & Development	Design and development of web applications including frontend and backend technologies	3
SW303	User Interface Design	Principles of UI/UX design	3
SW304	Software Project Management	Planning	3
SW305	Software Development for Mobile Devices	Design and development of applications for mobile platforms including iOS and Android	3
SW306	Software Design Patterns	Reusable solutions to common software design problems using established patterns	3
SW307	Agile Software Development	Agile methodologies including Scrum	3
SW309	Development Real-time Software	Design and implementation of software systems with real-time constraints and requirements	3
SW311	Software Construction	Practical techniques for building software including coding standards	3
SW401	Software Testing & Quality Assurance	Strategies and techniques for software testing	3
SW402	Reusable Software Architecture	Architectural patterns	3
SW403	Agile Project Management	Advanced agile project management techniques including scaling agile and managing distributed teams	3
SW404	Software Metrics	Measurement and evaluation of software quality	3
SW405	Safety Critical Software Systems	Design and verification of software for safety-critical applications in aerospace	3
SW406	Graduation Project 1	First phase of software engineering graduation project covering design and planning	3
SW407	Graduation Project 2	Second phase of software engineering graduation project covering implementation and evaluation	3
SW409	Component-Based Software Developments	Design and assembly of software systems from reusable components and services	3
SW410	Software Verification & Validation	Formal and informal methods for verifying software correctness and validating requirements	3
SW411	Service-oriented Architectures	Design of distributed systems using service-oriented and microservices architectural styles	3
SW412	Selected Topics 1 in Software Engineering	Advanced and emerging topics in software engineering research and practice	3
SW413	Selected Topics 2 in Software Engineering	Further advanced topics in software engineering with emphasis on current industry trends	3
\.


--
-- Data for Name: material_files; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.material_files (file_id, material_id, author_id, title, description, file_type, file_path, link_url, created_at, updated_at, announcement_id, text_content, file_size) FROM stdin;
\.


--
-- Data for Name: material_student; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.material_student (id, material_id, user_id) FROM stdin;
7	CS307	1386
8	DS305	1382
9	CB302	1382
41	DS305	1806
42	DS305	1807
43	DS305	1808
44	DS305	1809
45	DS305	1810
46	DS305	1811
47	DS305	1812
48	DS305	1813
49	DS305	1814
50	DS305	1815
51	DS305	1816
52	DS305	1817
53	DS305	1818
54	DS305	1819
55	DS305	1820
56	DS305	1821
57	DS305	1822
58	DS305	1823
59	DS305	1824
60	DS305	1825
61	DS305	1826
62	DS305	1827
63	DS305	1828
64	DS305	1829
65	DS305	1830
66	DS305	1831
67	DS305	1832
68	DS305	1833
69	DS305	1834
70	DS305	1835
71	CS307	1996
72	CS307	1997
73	CS307	1998
74	CS307	1999
75	CS307	2000
76	CS307	2001
77	CS307	2002
78	CS307	2003
79	CS307	2004
80	CS307	2005
81	CS307	2006
82	CS307	2007
83	CS307	2008
84	CS307	2009
85	CS307	2010
86	CS307	2011
87	CS307	2012
88	CS307	2013
89	CS307	2014
90	CS307	2015
91	CS307	1837
92	CS307	1838
93	CS307	1839
94	CS307	1840
95	CS307	1841
96	CS307	1842
97	CS307	1843
98	CS307	1844
99	CS307	1845
100	CS307	1846
101	CS307	1847
102	CS307	1848
103	CS307	1849
104	CS307	1850
105	CS307	1851
106	CS307	1852
107	CS307	1853
108	CS307	1854
109	CS307	1855
110	CS307	1856
111	CS307	1857
112	CS307	1858
113	CS307	1859
114	CS307	1860
115	CS307	1861
116	CS307	1862
117	CS307	1863
118	CS307	1864
119	CS307	1865
120	CS307	1866
121	CS307	1867
122	CS307	1868
123	CS307	1869
124	CS307	1870
125	CS307	1871
126	CS307	1872
127	CS307	1873
128	CS307	1874
129	CS307	1875
130	CS307	1876
131	CS307	1877
132	CS307	1878
133	CS307	1879
134	CS307	1880
135	CS307	1881
136	CS307	1882
137	CS307	1883
138	CS307	1884
139	CS307	1885
140	CS307	1886
141	CS307	1887
142	CS307	1888
143	CS307	1889
144	CS307	1890
145	CS307	1891
146	CS307	1892
147	CS307	1893
148	CS307	1894
149	CS307	1895
150	CS307	1896
151	CS307	1897
152	CS307	1898
153	CS307	1899
154	CS307	1900
155	CS307	1901
156	CS307	1902
157	CS307	1903
158	CS307	1904
159	CS307	1905
160	CS307	1906
161	CS307	1907
162	CS307	1908
163	CS307	1909
164	CS307	1910
165	CS307	1911
166	CS307	1912
167	CS307	1913
168	CS307	1914
169	CS307	1915
170	CS307	1916
171	CS307	1917
172	CS307	1918
173	CS307	1919
174	CS307	1920
175	CS307	1921
176	CS307	1922
177	CS307	1923
178	CS307	1924
179	CS307	1925
180	CS307	1926
181	CS307	1927
182	CS307	1928
183	CS307	1929
184	CS307	1930
185	CS307	1931
186	CS307	1932
187	CS307	1933
188	CS307	1934
189	CS307	1935
190	CS307	1936
191	CS307	1937
192	CS307	1938
193	CS307	1939
194	CS307	1940
195	CS307	1941
196	CS307	1942
197	CS307	1943
198	CS307	1944
199	CS307	1945
200	CS307	1946
201	CS307	1947
202	CS307	1948
203	CS307	1949
204	CS307	1950
205	CS307	1951
206	CS307	1952
207	CS307	1953
208	CS307	1954
209	CS307	1955
210	CS307	1956
211	CS307	1957
212	CS307	1958
213	CS307	1959
214	CS307	1960
215	CS307	1961
216	CS307	1962
217	CS307	1963
218	CS307	1964
219	CS307	1965
220	CS307	1966
221	CS307	1967
222	CS307	1968
223	CS307	1969
224	CS307	1970
225	CS307	1971
226	CS307	1972
227	CS307	1973
228	CS307	1974
229	CS307	1975
230	CS307	1976
231	CS307	1977
232	CS307	1978
233	CS307	1979
234	CS307	1980
235	CS307	1981
236	CS307	1982
237	CS307	1983
238	CS307	1984
239	CS307	1985
240	CS307	1986
241	CS307	1987
242	CS307	1988
243	CS307	1989
244	CS307	1990
245	CS307	1991
246	CS307	1992
247	CS307	1993
248	CS307	1994
249	CS307	1995
250	CS307	2016
251	CS307	2017
252	CS307	2018
253	CS307	2019
254	CS307	2020
255	CS307	2021
256	CS307	2022
257	CS307	2023
258	CS307	2024
259	CS307	2025
260	CS307	2026
261	CS307	2027
262	CS307	2028
263	CS307	2029
264	CS307	2030
265	CS307	2031
266	CS307	2032
267	CS307	2033
268	CS307	2034
269	CS307	2035
270	CS307	2036
271	CS307	2037
272	CS307	2038
273	CS307	2039
274	CS307	2040
275	CS307	2041
276	CS307	2042
277	CS307	2043
278	CS307	2044
279	CS307	2045
280	CS307	2046
281	CS307	2047
282	CS307	2048
283	CS307	2049
284	CS307	2050
285	CS307	2051
286	CS307	2052
287	CS307	2053
288	CS307	2054
289	CS307	2055
290	CS307	2056
291	CS307	2057
292	CS307	2058
293	CS307	1402
294	CS307	1455
295	CS307	1460
296	CS307	1477
297	CS307	1398
298	CS307	1361
299	CS307	1360
\.


--
-- Data for Name: material_teacher; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.material_teacher (id, material_id, user_id) FROM stdin;
4	CS307	1804
5	DS305	1804
6	CB302	1804
7	CS307	1797
\.


--
-- Data for Name: pinned_conversations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pinned_conversations (id, user_id, partner_id, pinned_at) FROM stdin;
\.


--
-- Data for Name: user_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_type (code, description) FROM stdin;
STU	Student
DR	Professor
TA	Teaching Assistant
ADM	Admin
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, uni_code, name, email, password, level, type_code, department, current_password, last_seen) FROM stdin;
1550	225073	Youssef Elsayed	225073@eru.edu.eg	$2b$12$zQTCdVb2WEy.61UgYJ0Ec.iml03sE7Qw4iBP6nEwmkPCcW6ojm9Fe	4	STU	Cyber Security	t	\N
1957	235234	Habiba Mohamed Ebady Mohamed	235234@eru.edu.eg	$2b$12$h7gPGIABEURxb0OTExFfM.RSXNuDCwHnR8vNBgqrESYsJpbRuEjKq	3	STU	Artificial intelligence	t	\N
1571	255272	Amgad Hassan Mahmoud Hassan	255272@eru.edu.eg	$2b$12$h2uz5EXHgKJN71tYtPL1t.b7H/RwTxvpRaCDUDhRog2KBn4Is7M8u	1	STU	general	t	\N
1386	225052	Alfred Ayman Henry Younan	225052@eru.edu.eg	$2b$12$jkJyxhmBy519aAGhcZTi8uojkJTplmTGELTX7/08SudWReEfjSaVm	4	STU	Artificial intelligence	t	2026-06-09 23:32:11.72051+03
1572	255273	Merna Mohamed Bendary Mousa	255273@eru.edu.eg	$2b$12$Zs1uz8dAds/xpk7o7uJmnuD3KM6DYj.pFhj2y8Dof..j5pK7RPVSm	1	STU	general	t	\N
1573	255274	Hamza Abdallah Ahmed Fahim Abdallah Ahmed Fahim	255274@eru.edu.eg	$2b$12$4TRJ3O568gSgqmnu5Z.px.rNWxScWMPUxpR2wYmeSPhAedYiRRxCC	1	STU	general	t	\N
1574	255276	Amir Ali Elsayed Eid Hameed	255276@eru.edu.eg	$2b$12$08.av.sJWvw0go7NUofLZuHmUNgZcSeMViLWzB4AWoP/5AuSIxoHG	1	STU	general	t	\N
1575	255278	Mohamed Ahmed Hosny Ibrahim Ali	255278@eru.edu.eg	$2b$12$qr5L2ED6ePkYVxrUDgVi7udJm1VTyuRhfVH0ZE02F0t6VLvrdVnOW	1	STU	general	t	\N
1797	afd8ce4d	Ayman Henry Younan	aymhenry@gmail.com	$2b$12$Bf/qVXQRcEp.MQS0TQY7COeVNxrmlXyO68Okia5CgRb6JvVT7tqAW	100	DR	\N	t	2026-06-09 16:40:30.202997+03
1360	205027	Ahmed Abd Elmenem Abd	205027@eru.edu.eg	$2b$12$ClWryhBNoRAAcafKTHYtyu4Ffg/YVoFThwJxlaShPS.OwEVVfLGS6	4	STU	Artificial intelligence	t	\N
1361	205030	Mohamed Nagy Elsawy	205030@eru.edu.eg	$2b$12$/ORbbx9h2/NKRBYBY5c2jOw70peCKllUN5rLQnLcNZYEv7eiC1l2K	4	STU	Artificial intelligence	t	\N
1362	215072	Adham Mohamed Abd Elhafeez	215072@eru.edu.eg	$2b$12$rGw2oWmCcvMqtqiI9dU1PuqFFTdDCfQpH.nNhC.4KdhD1f1JGOog.	4	STU	Artificial intelligence	t	\N
1363	215110	Mamdouh Mohamed Maher	215110@eru.edu.eg	$2b$12$db9a8KGFGe28i12y1TFote4aJnQuF72jUTKJT3uJqJiHELbZYWuIu	4	STU	Artificial intelligence	t	\N
1364	215115	Mariem Ashraf Ahmed	215115@eru.edu.eg	$2b$12$/fyiQq/YAV8L1j8x59775.Cq8NRWRJrl4vzILQbGH5tOVA0lSmRrm	4	STU	Artificial intelligence	t	\N
1365	225007	Salma Adel Ali Abdallah Mekled	225007@eru.edu.eg	$2b$12$SbuPL8E6RcYLwzWN7j2K0O1VAOg1m42SOeSuLv6un509UTud7Rb.W	4	STU	Artificial intelligence	t	\N
1366	225008	Habiba Mohamed Othman	225008@eru.edu.eg	$2b$12$5jJUbp9FoTeYtdldl/W54uX515XLFcPFUZIi6X1SSB0NdMoTp.eE.	4	STU	Artificial intelligence	t	\N
1367	225012	Yassin Hany Abd Elmoaty Abo	225012@eru.edu.eg	$2b$12$SGVnqbuNt8q97SjnSD9ig.o.UEXrlvBhgpOr/iNXOD1SQ9JsnjNK.	4	STU	Artificial intelligence	t	\N
1368	225013	Mai Mohamed Elsayed	225013@eru.edu.eg	$2b$12$wDnsZfxCSzbqCnRWNnsZFuqCnhdbrcpSjl2bkXZ3BFtoWUEI8EmNq	4	STU	Artificial intelligence	t	\N
1369	225014	Mohamed Mahmoud Zaki	225014@eru.edu.eg	$2b$12$U.nbQ43SajAcEKvR1gGd5ulPAmTr0izmkBO4.4VqDxlOSB2Izw3b2	4	STU	Artificial intelligence	t	\N
1370	225016	Abdelrahman Mohamed Hamed	225016@eru.edu.eg	$2b$12$6jm0fD1xTo7yF0m7Id0QKuB73.Vd.i9hS0PWgf4oyQbTaNFtoHtvK	4	STU	Artificial intelligence	t	\N
1371	225018	Malak Amr Abd Ellatif Abdullah	225018@eru.edu.eg	$2b$12$F4GmvQZNvigc3QXwzc7hx.5jbGccVpSvMK5ma4pv8KLJDpmOZfTH.	4	STU	Artificial intelligence	t	\N
1372	225020	Mariem Mohamed Awad Ahmed	225020@eru.edu.eg	$2b$12$GjMFslvliNDuDltlkbhw4u2Y1wOQAz9emRVjh3F89/aymXCakzOGe	4	STU	Artificial intelligence	t	\N
1373	225021	Mohamed Ashraf Helmy Abd	225021@eru.edu.eg	$2b$12$yKNxUf/4U/WWu.rrQpmxp.SuZumEPJ./YLyamz0j2NEks9imKTce.	4	STU	Artificial intelligence	t	\N
1374	225023	Youmna Alaa Mabrouk	225023@eru.edu.eg	$2b$12$xRzCpKn72AXXyjaT.MiFIOxTtrcwJ2y5Anvtiw3l.Asov7YpUocVO	4	STU	Artificial intelligence	t	\N
1375	225026	Ahmed Ayman Kamal Ahmed	225026@eru.edu.eg	$2b$12$PRkv1EGmN.OPLVpzWIe5FuIHRySLti9nlEg9BusU.ElowCY0MdqCy	4	STU	Artificial intelligence	t	\N
1376	225027	Omar Mohamed Kadry Salama	225027@eru.edu.eg	$2b$12$vLumEViVb6gxcePTIapI3Oadaq63Q2Hytb4/TeHtST7clL9AumlJ6	4	STU	Artificial intelligence	t	\N
1377	225028	Eman Mahmoud Mohamed	225028@eru.edu.eg	$2b$12$iRP0gUNfASr45MpSQWmDlO1AdyxSNcfCbeivCXPvQ8nE5thPCEatS	4	STU	Artificial intelligence	t	\N
1378	225030	Rana Mohamed Fayez Abd El	225030@eru.edu.eg	$2b$12$sHP16N/KR/qfYjLSuzd5Vemw7iVdMPbyfjvdTsF9u.JfGDqz./x3.	4	STU	Artificial intelligence	t	\N
1379	225031	Bassam Hassan Mahfouz	225031@eru.edu.eg	$2b$12$Cne2bc7c52ax79h0wLvLP.nKT7Mm0lFkIRMofcqswYREPNbqtDgL6	4	STU	Artificial intelligence	t	\N
1380	225032	Aya Mohamed Ashraf Abd	225032@eru.edu.eg	$2b$12$mdCIZxy2Bm8.w0e/3.qp0OGC0frtm9mXP7MINeTmrpllg7O7i531C	4	STU	Artificial intelligence	t	\N
1381	225036	Rawan Sameh Elshahat Ahmed	225036@eru.edu.eg	$2b$12$VfBuXXUt1RJMw2Zk6.Hri.mLSli7naWj0F9MBMU6.z.uVT1b/g7n6	4	STU	Artificial intelligence	t	\N
1382	225040	Ziad Tamer Hassan Mahmoud	225040@eru.edu.eg	$2b$12$fEgkqPu81BqGFWez5oCcfuSjACkfpsSgIFH2F3psil/3mY9fXmw3m	4	STU	Artificial intelligence	t	\N
1383	225043	Mariem Ahmed Mohamed	225043@eru.edu.eg	$2b$12$rLJdGL7Tdd8v3UUXoVAMR.GpbMo1r8zwTByR9AFl2d.uy80FlMSFG	4	STU	Artificial intelligence	t	\N
1384	225046	Mohamed Mostafa Ahmed	225046@eru.edu.eg	$2b$12$jqd9KDKErXyyrw7ugSLNUOB4oL11fw6M4EepUA69n79VFb.5QwNfK	4	STU	Artificial intelligence	t	\N
1385	225051	Mai Farahat Ibrahim Farahat	225051@eru.edu.eg	$2b$12$dpr3kAuJEEKY15O50fi6XOBpUbMkkWlAUc0Wwp5pSwKKNRou55QAK	4	STU	Artificial intelligence	t	\N
1387	225053	Sara Mohamed Adel Hussien	225053@eru.edu.eg	$2b$12$mUtEgahDAv3Zs5d3TQWrluWr6U8R8HIM7ChMAyeqO1C8n5f0kc.my	4	STU	Artificial intelligence	t	\N
1388	225055	Omar Hesham Abbas Mostafa	225055@eru.edu.eg	$2b$12$f0kdJvRI7srcvJRF9LXfxuLSRMQYAtAzu4C278LzbR1W3yYvXKjCa	4	ADM	\N	t	2026-05-28 04:08:28.890345+03
1389	225056	Basmala Azzam Ahmed	225056@eru.edu.eg	$2b$12$M1ns9Leatj1JZXe/NzdvLOFqCt/adrsO0me4vhVUsC0quMdR1RiL.	4	STU	Artificial intelligence	t	\N
1390	225059	Esraa Mostafa Mohamed Abd	225059@eru.edu.eg	$2b$12$NQkagVbNizj25oNBTiB8CeTluKyAD.5zoCqAALqlnG8QHzgrVou0O	4	STU	Artificial intelligence	t	\N
1391	225060	Sara Diaa Mohamed Abu Elnoor	225060@eru.edu.eg	$2b$12$J8s0KviiKiO/w7U0drE9g.wPOy45fq0P/WmXNaHpLt4LajuTceODu	4	STU	Artificial intelligence	t	\N
1392	225061	Bassant Taha Ramadan Gharib	225061@eru.edu.eg	$2b$12$tCjd9nK6AsGC5eDUxKl9kuuUvTDrPM.SqPW5fBO0HSw.jd2SbADCG	4	STU	Artificial intelligence	t	\N
1393	225064	Yomna Ashraf Mohamed Abd	225064@eru.edu.eg	$2b$12$FjVD54mS94rWstWHohPwceCUAsG4xCbXl8FI5BOQ7tvhtHx8ovoja	4	STU	Artificial intelligence	t	\N
1394	225067	Menntallah Mohamed Fathy	225067@eru.edu.eg	$2b$12$lkBb.2WAcv3tYzu.As1rUObRWxGBayDZpS5YbIWZC7TcvyMFKpQCO	4	STU	Artificial intelligence	t	\N
1395	225068	Nada Ayman Abdullah	225068@eru.edu.eg	$2b$12$u9lGD/QA1tcNgPQDp.mP/e0n833nlA543AUuW4mNwCS4bJgA8PKfW	4	STU	Artificial intelligence	t	\N
1396	225070	Ziad Mostafa Abd Elwahed Abd	225070@eru.edu.eg	$2b$12$s.5M28TrayjXm.LoK7jAV.QAU1UBLQPOZ5Udv9gqxiG0rTCEGipOq	4	STU	Artificial intelligence	t	\N
1397	225072	Ahmed Mohamed Ahmed Fayed	225072@eru.edu.eg	$2b$12$/l7Zno2YdLf91hkvt6R8d.H/aICEcPtJxEFStwv3XoyqNG1VUYf7a	4	STU	Artificial intelligence	t	\N
1398	225077	Omar Mohamed Fawzy Helal	225077@eru.edu.eg	$2b$12$UaXXr9KvVoWz0pJL330kmOQ3/aQKA8Okq7XU8kBka6/Gp4d5stnii	4	STU	Artificial intelligence	t	\N
1399	225082	Ahmed Ali Mohamed Mohamed	225082@eru.edu.eg	$2b$12$8fesSq2wAUkaeP.stx6tpOKbV1xpNIFbQPacf1jEOHYQ.OFp9Usj6	4	STU	Artificial intelligence	t	\N
1400	225090	Rodaina Mohamed Abd	225090@eru.edu.eg	$2b$12$a7XRG2JPkyLaQ21CDsOToORPavCOzEY60UyhwDnuCLiSOjaKcFCom	4	STU	Artificial intelligence	t	\N
1401	225092	Yasmeen Reda Goda Abd	225092@eru.edu.eg	$2b$12$76jlR77GXASi8rDr6Nz41uJ8tFJrmAIgKUx75y5nkYXQsue4RUZLW	4	STU	Artificial intelligence	t	\N
1402	225096	Mohanad Sabry Mohamed	225096@eru.edu.eg	$2b$12$xvwmDAA7895JSi/XnBroreGLWwGneq.MsgYvqRAY7c4NTvUIMYq4u	4	STU	Artificial intelligence	t	\N
1403	225104	Lina Elmoez Ibrahim Zoarob	225104@eru.edu.eg	$2b$12$/rDAUKOSOWrWZaiQaAf8Muyn5LeatdMptlSFl/EAP3HVhJ694ekHG	4	STU	Artificial intelligence	t	\N
1404	225105	Aya Essam Abd Elaziz Ahmed	225105@eru.edu.eg	$2b$12$iApAjJxdbZtQrwYipUGdde9I2ljkgInN/COEA78OHYuJWQW8cZj9.	4	STU	Artificial intelligence	t	\N
1405	225107	Ghada Khalil Ali Khalil	225107@eru.edu.eg	$2b$12$ZBQfQVzc0y0tOzY5VQexE..pqzG6n8KEZZceAnKzCrrJ.lNqBYIZS	4	STU	Artificial intelligence	t	\N
1406	225108	Mohamed Soufy Elsayed Soufy	225108@eru.edu.eg	$2b$12$fiTmmr9i2wCSuFBLvgfpTO8U6i2xgf9ihBZjp4fwHXdpbn3ILF.nK	4	STU	Artificial intelligence	t	\N
1407	225113	Rawan Ashraf Khalil Abd	225113@eru.edu.eg	$2b$12$h11FTqo6B640xEzSeULp7ekfic3JPI2Fk4dNzGqzWBsfuH9wTYb5y	4	STU	Artificial intelligence	t	\N
1408	225115	Ashraf Ibrahem ElSayed Ghonim	225115@eru.edu.eg	$2b$12$b.7lGtlByh1SP10Y3Eo8r.cHGJo6TrmhZwBt0EbKUwoFUdm3BmIym	4	STU	Artificial intelligence	t	\N
1409	225118	Shahd Rabei Shaban Yossife	225118@eru.edu.eg	$2b$12$5Qrs8IGn9YmiD51XcpywCub97Z9m/QWMBy87EJyZFD41K.XzNIYee	4	STU	Artificial intelligence	t	\N
1410	225119	Aya Yasser Ahmed Tawfik	225119@eru.edu.eg	$2b$12$Zoz7uHx8zn5/TY9QSaCfg.DtoV26G3S8PPrvgJzMeK7KruurZzmGy	4	STU	Artificial intelligence	t	\N
1411	225121	Kareem Mamdouh Hamed	225121@eru.edu.eg	$2b$12$ieFufojOERK80RiZXv6UUuAARqn4PIt2cJ/5BNTqNVy6hkHDKvAPm	4	STU	Artificial intelligence	t	\N
1412	225122	Ziad Mohamed Ahmed	225122@eru.edu.eg	$2b$12$czTeFEzMvpp3OfeV0bDmpOVapk.aLPIwpHp0tORpM8sZj0OYaDk5O	4	STU	Artificial intelligence	t	\N
1413	225125	Menna Allah Elsayed Mohamed	225125@eru.edu.eg	$2b$12$MVSeCgSSpHfVu3DPHjSFBeOlR7TWpq/DyceIY4s8SrUB3c49pwxgu	4	STU	Artificial intelligence	t	\N
1414	225126	Sondos Mohamed Samir	225126@eru.edu.eg	$2b$12$eHP5qES26frTQ8KwIqr5ZeNJwPG1hUwWd1CeSCEx1GNTfuTJWCD/G	4	STU	Artificial intelligence	t	\N
1415	225127	Habiba Amr Farouk Mohamed	225127@eru.edu.eg	$2b$12$T0jyal1Gf.3l1XMGnCA47e6PyO.Cvo3rVa16sp6ZPCYtQiQ5ku02a	4	STU	Artificial intelligence	t	\N
1416	225128	Malak Eslam Omar Ghouneimy	225128@eru.edu.eg	$2b$12$hU.o5uxcatUZluhsqukFTe7VmU2nWUYdPlPF3MzwBK11yOjIQ8GFK	4	STU	Artificial intelligence	t	\N
1417	225129	Mariam Ashraf Ragaei Saad	225129@eru.edu.eg	$2b$12$wXZPmu62YvSYR9MSNA7XJuz2eVJmp11NKJf5bIVWPj2Ai2LGOfPii	4	STU	Artificial intelligence	t	\N
1418	225130	Maryem Ahmed ElSayed	225130@eru.edu.eg	$2b$12$NGALKHgWb3V8Bq41kK6D..9MKokbB30rclB4JFaY86BPayaOqCkqi	4	STU	Artificial intelligence	t	\N
1419	225131	Hamed Mohamed Hamed Abu	225131@eru.edu.eg	$2b$12$.WTlfw.V/fnkZrQwnD0eqOgNXeurm8yHyIf4r4Wxc/z0oLpgvOCcC	4	STU	Artificial intelligence	t	\N
1420	225132	Nada Mohamed NabelMaree	225132@eru.edu.eg	$2b$12$srrQFx9cUHM/Wv9kZWCeAexsn91ywjINU2m85AtpQQ/.yCLIV6X.6	4	STU	Artificial intelligence	t	\N
1421	225134	Rana Ali Elsaied Ali Elkheshen	225134@eru.edu.eg	$2b$12$f7Fhu8fzeO5FPMZqg4qXo.oU.iMKN0yN4BtRCIKuNSaW3JNznhQTS	4	STU	Artificial intelligence	t	\N
1422	225136	Nada Ehab Abdelrahman	225136@eru.edu.eg	$2b$12$RKHI/x2KviDsCs8NHtJ4Y.u2kZv4096nitEjyYQtQnstKH/nJCQti	4	STU	Artificial intelligence	t	\N
1423	225139	Amir Malak Eskander Labib	225139@eru.edu.eg	$2b$12$XX6Slq..tH/pZU3ZveLP/enaoKAhf8NhwB6n/77SuNzaMyUC51eRK	4	STU	Artificial intelligence	t	\N
1424	225140	Ahmed Ayman Mohamed	225140@eru.edu.eg	$2b$12$w9zAzsCBZ3X.x2wWQSdzrudgCVSozGQqGcu8vcXE/uvn5MopYq49G	4	STU	Artificial intelligence	t	\N
1425	225141	John Amin Wadea Amin	225141@eru.edu.eg	$2b$12$obr6l/UVhc3khCbooT1EkeIjLZS6iuDhxeVqXEFbhHXFAeqoPPYsC	4	STU	Artificial intelligence	t	\N
1426	225142	Ali Ahmed Sayed Ahmed Ali	225142@eru.edu.eg	$2b$12$/b2.me8hqeijERDFABL5vuniGLS93jI0jE0kYyea3wpt42C/FPHK2	4	STU	Artificial intelligence	t	\N
1427	225146	Yousef Abdelsalam abdelwahab	225146@eru.edu.eg	$2b$12$QrfRwgNFM4UDey62Tv4LYeaLL.xzuK3mjXCXZs13bx2B8.Hb0xGIS	4	STU	Artificial intelligence	t	\N
1428	225147	Abdelrahman Hosam Mostafa	225147@eru.edu.eg	$2b$12$sbGnBVkPvbD3v1RICu91Qu/wxoiwz7/yOkB4cWs9rHhYok.O0N7OW	4	STU	Artificial intelligence	t	\N
1429	225148	Youssef Botros Labib Kirols	225148@eru.edu.eg	$2b$12$viRPrgEvGDD3.rQJcmLC.eo/qOhR6kOQXxp5btwsaca0Q0mcLmGWa	4	STU	Artificial intelligence	t	\N
1430	225152	Hisham Mohamed Moustafa	225152@eru.edu.eg	$2b$12$.UGHuSgLhUVlHl1a9T4gXOlqMtPYR0L7EMQRE6.dHkSVDqVAEoKj.	4	STU	Artificial intelligence	t	\N
1431	225154	Mira Saad Shoukry Yousef	225154@eru.edu.eg	$2b$12$/VtFIiKd9ciqKzwrYw42KuohXq2wHvQpgyV7lrqNPJRJfUzcgwM36	4	STU	Artificial intelligence	t	\N
1432	225158	Salma Hossam Elsayd	225158@eru.edu.eg	$2b$12$e6OUBp/nBSsTCsRE1YalAudrXfXPlkaOTzQSwAippBIMVB2M36FHm	4	STU	Artificial intelligence	t	\N
1433	225160	Habiba Mohamed Rezk	225160@eru.edu.eg	$2b$12$xxcMI.T29B0ddA03fFIyTO9uT.PU/4lBL35epeQt1uj.texIrcH8u	4	STU	Artificial intelligence	t	\N
1434	225165	Shams Ashraf Ibrahim	225165@eru.edu.eg	$2b$12$h2fMSsPFgCCl6ZBYRpwZUeD9AI6iXsV/h477ctHL3CjMQDmn99Z3q	4	STU	Artificial intelligence	t	\N
1435	225166	Mohamed Osman Mansour	225166@eru.edu.eg	$2b$12$IvskcsflAoQYSQqESMnMhucGeE60K/lIeZy8fBABf0bw9NBypEZ6i	4	STU	Artificial intelligence	t	\N
1436	225167	Mohamed Elsayed Abdulbaqi	225167@eru.edu.eg	$2b$12$yLdqu4aGARfb0Qd95qjvUeYZ44BcsFudGB.SrMtSMhhqB7.XSnpFa	4	STU	Artificial intelligence	t	\N
1437	225168	ahmed magdy mohamed aly	225168@eru.edu.eg	$2b$12$7YDM74NHTlF5JBM8ZX966.moDa9SHwtMrsejvhaUKYyiM08IpIo8a	4	STU	Artificial intelligence	t	\N
1438	225169	Medhat Mohamed Elsaid	225169@eru.edu.eg	$2b$12$mbAFjHqrzcS9LveBuO47keCvopR5dTUytBOKlD/FDIo8hpE6o/IX6	4	STU	Artificial intelligence	t	\N
1439	225170	Tarneem Magdy Naguib Daood	225170@eru.edu.eg	$2b$12$QENhv6LeoDxNC4XFivk4SefNwnZvDB6YSIv6kIA9S9pPZBpq6jWku	4	STU	Artificial intelligence	t	\N
1440	225172	Yousef Ahmed Mohamed Abdo	225172@eru.edu.eg	$2b$12$8IpTEl0NytZ2o7jpFRKioOV7thtwcMFcVNyb3DbHaB8fhjyqhZ23G	4	STU	Artificial intelligence	t	\N
1441	225176	Arwa Hassan Abdelkader	225176@eru.edu.eg	$2b$12$787KLHkgPGxsPRSXx4xyiOxcd7D799kC6e8m/2bhQglRqKlf7ToKe	4	STU	Artificial intelligence	t	\N
1442	225178	Raghad Adel Mohamed Ahmed	225178@eru.edu.eg	$2b$12$xLlhpAWFzMGfLxBnOpz2pOnaX4N3qDDISPdns5Ngb5F2WdZ74sd9a	4	STU	Artificial intelligence	t	\N
1443	225179	Paula Maged Fahiem Youssef	225179@eru.edu.eg	$2b$12$.kshYqRv9XXI8bAHDalya.vwEpBx2q44YuywY1AAvnfOyIm2kA9IC	4	STU	Artificial intelligence	t	\N
1444	225180	Manar Mohamed Ahmed	225180@eru.edu.eg	$2b$12$flZCaBHSJ1CgW.zBAzPUZutfFoijDtVcJOKbwKeu2RuRtkT8EfSRa	4	STU	Artificial intelligence	t	\N
1445	225182	Amr Hamdy Abd Elmawgoud	225182@eru.edu.eg	$2b$12$2c/7AePQ8Qfen2Wrf0I3vOlO8QyD0VsvpEsku1WgC2OEvjJI4dSLe	4	STU	Artificial intelligence	t	\N
1446	225185	Seif Eldin Mohamed Tolba	225185@eru.edu.eg	$2b$12$ebOMpVz.dMInFn3VN7jZU.1VgKSCGkffPW9xxw7k0ulxfi8Nl9gci	4	STU	Artificial intelligence	t	\N
1447	225186	Akram Mohamed Mohamed Ali	225186@eru.edu.eg	$2b$12$csnXN.rN9r1FRHJ.HUMWWOHSn5Pv4.N2AygrWgWZZBR9ZvI0Lm90S	4	STU	Artificial intelligence	t	\N
1448	225187	Mariem Abd Elmonem	225187@eru.edu.eg	$2b$12$ZOKnCVZ6Jdo88/xW9N8MMuVxX3n8iHObtOyKFx6cPtdkLhF0csBMe	4	STU	Artificial intelligence	t	\N
1449	225191	Sherif Ashraf Yahya Ali	225191@eru.edu.eg	$2b$12$IJViiwaNNwxyX8QZp1PbY.7rV3tGn/QU4ZbQAg/cP7f4tsmxs3WCu	4	STU	Artificial intelligence	t	\N
1450	225195	Amr Khaled Abd Ellatif Elnaggar	225195@eru.edu.eg	$2b$12$2Sxl2vokVhNR2VcLXZyai.zU0F6iXG6RcslNtlW.cw14Hh1gNLktC	4	STU	Artificial intelligence	t	\N
1451	225198	Mohamed Magdy Abdelaziem	225198@eru.edu.eg	$2b$12$8Vs23EgWew0eAY/AogrCKeMsBYkpC8z9Xmdlf5YzhQsbEG/MtZljK	4	STU	Artificial intelligence	t	\N
1452	225199	Hisham Khalifa Mohamed	225199@eru.edu.eg	$2b$12$hS0BzDeZJY395jvjJSPreOQ2JVByq/Hex93HMstcFFj6s1oATo1ha	4	STU	Artificial intelligence	t	\N
1453	225200	Mahmoud Maher Mohamed	225200@eru.edu.eg	$2b$12$EaagtSdNRYoGKAIkevuHcuh3eyGAIFet.5XX8tKoTxMfE0U9ia8IS	4	STU	Artificial intelligence	t	\N
1454	225201	Shamseldin Mohamed	225201@eru.edu.eg	$2b$12$Jb0Hd53S6SkL26PsH4Hv9e2DCdHkffbTWIPv3smBglg5yJm.xWWoK	4	STU	Artificial intelligence	t	\N
1455	225202	Nanees Hossam Mohamed	225202@eru.edu.eg	$2b$12$d35KJQX3Kd.SoGoRXiT8teAlN9x0nmPSr/2h013aQqKOZO2dokZkK	4	STU	Artificial intelligence	t	\N
1456	225206	Yosef Ahmed Metwaly Azab	225206@eru.edu.eg	$2b$12$/w34FCkdsWWKytvMIGbYEeo/fc3ojxwnOQIWgFqVaVtQGdnl4..Ga	4	STU	Artificial intelligence	t	\N
1457	225207	Farah Nabil Abdelsadek	225207@eru.edu.eg	$2b$12$QfnuYm.8oSC6Y6b7EtDRBO0tuIXCaik85ALlssr97J/DJ4LDYshaC	4	STU	Artificial intelligence	t	\N
1458	225212	Assem AbdElhamed Zake	225212@eru.edu.eg	$2b$12$VZbzO.aP9k47mwGpa2nkiuTR3Syt3YaeuHn7jv2aRfzYqW0XfMFh2	4	STU	Artificial intelligence	t	\N
1459	225215	Raneem Mohamed Ibrahim	225215@eru.edu.eg	$2b$12$FdiUwXpL9uHO8kU2vEPxIOAm3usBScmrdILpvQ0/TSE97XSn3LWVS	4	STU	Artificial intelligence	t	\N
1460	225221	Yousef Talaat Esmail Ali Elnagar	225221@eru.edu.eg	$2b$12$NILtVnbEnOXbhjLi/MrJFex52Fwx2nacF.6OX.zULfgGVTuRACbi6	4	STU	Artificial intelligence	t	\N
1461	225222	Youssef Elsayed Abd Elghany	225222@eru.edu.eg	$2b$12$sltNuLJWVlCGUJQbdmU87.8.xEnuPcbON81zv7rRWoNtM6CO4LxYW	4	STU	Artificial intelligence	t	\N
1462	225224	Saif Eldien Ibrahim	225224@eru.edu.eg	$2b$12$rHNQHcc3h2m.rPu9gJZbheocxIoLUo7wa5psx3zViKhNYCkfEczKu	4	STU	Artificial intelligence	t	\N
1463	225227	Rawan Essam Gouda Fahmee	225227@eru.edu.eg	$2b$12$y7ELANGMyhqKPs2nNlHd5O/cbHzCxrWMhSIEYIuiaPftfvTEs7wji	4	STU	Artificial intelligence	t	\N
1464	225228	Rawan Khaled Fakree Mahros	225228@eru.edu.eg	$2b$12$kktxCy7WmX.woers.XNB9uQ32ZncjKSNSp03oswU9gOTwgTHRIQE6	4	STU	Artificial intelligence	t	\N
1465	225230	Ahmed Alaa Elsayed Ahmed	225230@eru.edu.eg	$2b$12$pa/eKnNF99pBRQQKauUcq.R4nnLUcmfNM/BuL75WVfA7RJce154yO	4	STU	Artificial intelligence	t	\N
1466	225232	Tasneem ShehabEldin	225232@eru.edu.eg	$2b$12$tS75YVNKO7f2h2r.RoBPt.ZKFlZFb62hMHjvaHgyUI9ojDAlKAT5.	4	STU	Artificial intelligence	t	\N
1467	225234	Mohamed Ahmed Mohamed	225234@eru.edu.eg	$2b$12$zRMezKezCNdrZAm2.jrV..rD59LBVbqcoEuxM1REYxz77xL.vyt.a	4	STU	Artificial intelligence	t	\N
1468	225235	Ahmed Yasser Ahmed	225235@eru.edu.eg	$2b$12$2ZHP70NK/TZ8sGNQI0FcduoXwAuKwrUmIzAWw2KRbNL5T77sMd3dq	4	STU	Artificial intelligence	t	\N
1469	225236	Ahmed Ramadan Abdelsalam	225236@eru.edu.eg	$2b$12$BYcaEti0vddh0Re4zAhWEuYXfYhlzFGs.w.5D9cTWKcfcq1zy7/F2	4	STU	Artificial intelligence	t	\N
1470	225237	Aya Mohamed Anwar Omer	225237@eru.edu.eg	$2b$12$ACyCENJQSG/gTMLv2n6nse199kjjwsVvmQof4UNw8KcHNrzZkCeOa	4	STU	Artificial intelligence	t	\N
1471	225238	Omar Khaled Tokal Morsy	225238@eru.edu.eg	$2b$12$XQfgPG/JabX/ckfIaQ4ZtOLBh7GCfCFK2k8jxN57KqfX2aBfaVE0C	4	STU	Artificial intelligence	t	\N
1472	225240	Marim Gomaa Hosiny AbdQader	225240@eru.edu.eg	$2b$12$9E9wP6gpr23VgMckjl2tEOgYjMURjgGrP0rsqIrm8t8vH0w8dX.J.	4	STU	Artificial intelligence	t	\N
1473	225241	Yousef Emad Eldin Mohamed	225241@eru.edu.eg	$2b$12$UuC74rpDRWsPF9wcc/z8huiaaAsla2NjrEFJH7Ibk3lYbz6NBriJm	4	STU	Artificial intelligence	t	\N
1474	225242	Mohamed Shaban ElAdawy	225242@eru.edu.eg	$2b$12$bCVdfAAV4XVqLOf/CS1rluwc1Wh6nNhovsDOS6YaNA5DqZXqei8YK	4	STU	Artificial intelligence	t	\N
1475	225243	AbdElHamid Awad AbdElHamid	225243@eru.edu.eg	$2b$12$ySCTFHGkF9siuQ/GgO.AuOA983m8IUKnOPv.NxiKwd11yDZ0nFFma	4	STU	Artificial intelligence	t	\N
1476	225244	Yousef Farag Farouk Sherbing	225244@eru.edu.eg	$2b$12$AlUozr9d9N8ANK8dy3IBLeV6fqNTZFpOGoA2NdXBlLUk.r/kMCshu	4	STU	Artificial intelligence	t	\N
1477	225246	Fadi Hany Raouf Toma	225246@eru.edu.eg	$2b$12$ReoYN9SMbomqyTclNYxCWu4SGcIYQH34FfNSrMhlSCZo60SAhHf/e	4	STU	Artificial intelligence	t	\N
1478	225249	Islam Fouad Fattouh Meselhe	225249@eru.edu.eg	$2b$12$bNgiaH1KRHEkw1hryorcz.uJESe9cvK5LC6S9QyoYucqt/Uh372r.	4	STU	Artificial intelligence	t	\N
1479	225251	Ahmed Kheder Ali Mohamed	225251@eru.edu.eg	$2b$12$JwUGybW4mNcwk0mtLZaNAOzBQQu/hRA/Fla39srf2RM/k6oHFrRjO	4	STU	Artificial intelligence	t	\N
1480	225252	Abdullah Mohamed	225252@eru.edu.eg	$2b$12$Dy3yEL7DBGiBlJ.brVsyueR9iPHoqcDL5xjwSJ.FqCcWBWwihjPPy	4	STU	Artificial intelligence	t	\N
1481	225254	Mayada AbdElMonem	225254@eru.edu.eg	$2b$12$Y0vft62QPy0qZVgo.Q5BvOr1J7A7cyqucBl9FxT9XO0TrtGZccXIW	4	STU	Artificial intelligence	t	\N
1482	225255	Amr Ali Amin Zakzouk	225255@eru.edu.eg	$2b$12$ohAMz894Dz7vYrEJQFg9deZZsgkRPGpmdFY8izFS85dM5gybJ4kNW	4	STU	Artificial intelligence	t	\N
1483	225256	Abd Elrahman Samy Abd	225256@eru.edu.eg	$2b$12$ptr3d6ObjN9e6L4TTZ0I9.68bWVuLbe6bLYIttb2x58MZf9RxRTxu	4	STU	Artificial intelligence	t	\N
1484	225257	Mohamed Ashraf Mohamed Ali	225257@eru.edu.eg	$2b$12$Hr427tOecdpePPZ41.Br0ujieRCJXI9y6z5HO0OUhRbCy2/kFP9zG	4	STU	Artificial intelligence	t	\N
1485	225258	Ahmed Gamal Abo Elnaga	225258@eru.edu.eg	$2b$12$KzOvJ93qqEzh38K2BBA7uueHM8Xn9xvrFuY8mTrttaCZxlsu5N4vu	4	STU	Artificial intelligence	t	\N
1486	225259	Mohamed Soltan Mohamed Abd	225259@eru.edu.eg	$2b$12$fKUUBP/HBoBBKXzxBSOW2eNs/JkGAjdhh4zsHeZEoUXd4I9fQualS	4	STU	Artificial intelligence	t	\N
1487	225260	Aya Reda Mohamed Elnaggar	225260@eru.edu.eg	$2b$12$KirsD9g3CmoDwmmcxlpkIuvzbzLN1RmWS82i0serSonreAKp1SG6q	4	STU	Artificial intelligence	t	\N
1488	225266	Morcous Deryas Aziz Fouad	225266@eru.edu.eg	$2b$12$MwpfdJbZCY/b4CC3AYsda.wNf5YrPAKj./BFR4gov6O1gksc377wS	4	STU	Artificial intelligence	t	\N
1489	225267	Youssef Ahmed Mohamed	225267@eru.edu.eg	$2b$12$teCNZzOeqaytS.DTP8.1oeYZBLWtrp.PTvFG0l32wsQEjkOxdzNka	4	STU	Artificial intelligence	t	\N
1490	225268	Mostafa Mohamed Mostafa	225268@eru.edu.eg	$2b$12$24ubar3ze9dfAEdEeib1rOSG7y8bUddTz/0T5ganTxvwTFIGgKYma	4	STU	Artificial intelligence	t	\N
1491	225269	Ahmed Elsayed Abd Elrazek	225269@eru.edu.eg	$2b$12$lpnAOt37POLXUokTHnSjrOGokPid1SEErS.fvFZHTdg4o7FtWcSKO	4	STU	Artificial intelligence	t	\N
1492	225274	Hanaa Ayman Mohamed	225274@eru.edu.eg	$2b$12$/DNZS4kEvPDR29dgz5WhceCakXnrWz9CLAx6vbCSK6Fe.c2Rmtwky	4	STU	Artificial intelligence	t	\N
1493	225275	Nour Eldin Kamal Nour Eldin	225275@eru.edu.eg	$2b$12$9XRbgb37ZYXUjplqaW42LOdXF6RDuF7U2UCr6Te1nuz/L6706JO1G	4	STU	Artificial intelligence	t	\N
1494	225276	Menna allah Raee Amin	225276@eru.edu.eg	$2b$12$f2EkLM8Tflw8TNkAWaoOAOEWrmvf1zgUBSerUV7eTbw.QIrcEWCeW	4	STU	Artificial intelligence	t	\N
1495	225277	Abdelrahman Ahmed	225277@eru.edu.eg	$2b$12$PlJn5lB9Y.vZ/sZZVXDucODFcPWduHKGnvp3iYuEr4D5Z3hy91w0K	4	STU	Artificial intelligence	t	\N
1496	225278	Abdelrahman Ahmed Khamees	225278@eru.edu.eg	$2b$12$q1qLEuNeQGKrSRWNmcMIFOpVU9J69enIcXyYfUDGLt1z/hMnEZEyK	4	STU	Artificial intelligence	t	\N
1497	225279	Aisha Hassan Mohamed	225279@eru.edu.eg	$2b$12$stt4FjkUJix2pSVSbi7ASurApd5i0tx7OQtJ1SuwyjgmNck6vvdFy	4	STU	Artificial intelligence	t	\N
1498	225280	Shahd Khaled Fathy Mohamed	225280@eru.edu.eg	$2b$12$3zlpt37bHBsFyVUkyGWLg.YRY9XXd4Qm3OihSG2U.CJabg29BD802	4	STU	Artificial intelligence	t	\N
1499	235044	Mohamed Abdou Elsayed	235044@eru.edu.eg	$2b$12$enf8kQ6d8i1jfEgboXM/..FKx370gsKODTVMHn/RdiiYF/GZuoufS	4	STU	Artificial intelligence	t	\N
1500	235466	Abdelrahman Omar Elsayed	235466@eru.edu.eg	$2b$12$Fh43PjDafgipExhSwyXiC.1zK3SafjFIAaRywXAeU2gWTy8OF.0oK	4	STU	Artificial intelligence	t	\N
1501	225019	Rokaia Amer Abo Elmagd Masry Ahmed	225019@eru.edu.eg	$2b$12$nj9IvUG5YjE1N8LwQ.cVO.KSdi/1gpILRDftxanScR5AZLqCMhZk6	4	STU	Cyber Security	t	\N
1502	225024	Seif Eldin Tharwat Mokhtar Ahmed Abdullah	225024@eru.edu.eg	$2b$12$DrKXPY2QSJKCxUVS8jOczubTbY0blE9um17hSSdbl0MrIBUTLawta	4	STU	Cyber Security	t	\N
1503	225034	Ahmed Mohamed Abd Elrahman Hussein Allam	225034@eru.edu.eg	$2b$12$Tw.T53s3bcRFPepB2dtddeW4x92424rozsD/Z.dXSo/w5epMGEqzK	4	STU	Cyber Security	t	\N
1504	225038	Verina Ramy Kamal Ibrahim Elzahr	225038@eru.edu.eg	$2b$12$XofGxEOXLYcMCAE6MHyJO.sW3uNtjSpFxmq0F8gseXNDUpUrv5k..	4	STU	Cyber Security	t	\N
1505	225066	Antony Yohanna Azmy Mosaad	225066@eru.edu.eg	$2b$12$d9vJEqKE..jqSP2FkIydrud.SDkwD7lC16YNCCC82ujUkySIFbXxa	4	STU	Cyber Security	t	\N
1506	225098	Mohamed Elsayed Mohamed Khafaga	225098@eru.edu.eg	$2b$12$FrL26qT3YVsA6wu8L91Fn.WOcj3K2LX1O2w.KlLOQKMAHFS5ydOfq	4	STU	Cyber Security	t	\N
1507	225102	Heba Hany Mohamed Elnaggar	225102@eru.edu.eg	$2b$12$BzJEa4ZkQ.kF/sbaHQgbfOj2uxDVstJYyv3gJJBBHSSCUY6CcMtuu	4	STU	Cyber Security	t	\N
1508	225135	Sama Elsaid Mohamed Abdeaal	225135@eru.edu.eg	$2b$12$ONuMImlf8RsgUTKu.4Mx.uCOqvq6iTQd3pT7XS.XfWVV3pfKBUmRS	4	STU	Cyber Security	t	\N
1509	225150	Basmala Alrefaay Alrefaay Ahmed Seada	225150@eru.edu.eg	$2b$12$c7k7ayH5tcKyY7XFVZofOO8ukGH5jWucL0wmT6cjjaFwaFjj4mODy	4	STU	Cyber Security	t	\N
1510	225175	Radwa Ibrahim Mohamed Soliman Serageldien	225175@eru.edu.eg	$2b$12$2Altqos/SrQhXVQo.Bc8luceFmMXaim5C0DcOJqa/t4JMCrBQrisK	4	STU	Cyber Security	t	\N
1511	225192	Sohair Hamed Mohamed Ahmed	225192@eru.edu.eg	$2b$12$yYl44H1aOBN9UO986EjOeuELGuSTxgfyX.3dmvoSOkTcV1nV3/vk6	4	STU	Cyber Security	t	\N
1512	225193	Samuel Ayman Yacoub Morcos	225193@eru.edu.eg	$2b$12$CCFrizHGv2n3F9B8/7rdGOWjAz8FyLLvYyEsE7b04NsQo2QkQeA2q	4	STU	Cyber Security	t	\N
1513	225196	Youssef Ali Braya Zahker Noaman	225196@eru.edu.eg	$2b$12$NWmI/ysgYarT00wRnD4meOyHZMuVHvYux/AO4WNaieySC4vVEFIty	4	STU	Cyber Security	t	\N
1514	225204	Yosef Hisham Aabed Abdelrahim Mohamed Elhabashy	225204@eru.edu.eg	$2b$12$5YatTmnN44jBO5RcpqNQn.WTy7qmpmGgtHwUM/6cdbrBovtVGeVyO	4	STU	Cyber Security	t	\N
1515	225210	Omar Ahmed Samy Abdelghafar	225210@eru.edu.eg	$2b$12$jgMtZJ7iL9gc6xeFJPIWvesJ2kqd9Qq8Th9MWXuty7oJB2zwwdgLW	4	STU	Cyber Security	t	\N
1516	225270	Zeyad Emad Ragab Eldidamouny	225270@eru.edu.eg	$2b$12$kjegbP/BMX8JjKlqySz63eq0WKW6SAIvmLs8NEPVwG5PBAdhV9v7G	4	STU	Cyber Security	t	\N
1517	225272	Noureen Saeed Mahmoud Mohamed Mohamed Abd Ellatif	225272@eru.edu.eg	$2b$12$rjfUnI12EbFUHWdFE.ZDJu91RsW97MnoCsiPJkxJyUDxy/QbfWeLS	4	STU	Cyber Security	t	\N
1518	235035	Ahmed Abdalla Mahmoud Metyale Emara	235035@eru.edu.eg	$2b$12$qx164HLu36jbRG3ttPIgQerI.OzyjSHcJMBf8T.S2wXSAoS.Wrcpy	4	STU	Cyber Security	t	\N
1519	235259	Ziad Mohamed Naguib Elsayed Mohamed Ebrahim	235259@eru.edu.eg	$2b$12$06twNkspRvs5Itkw14pBke.mSNvbzUzQ23RYQpkJT4hVPFMsZsIBO	4	STU	Cyber Security	t	\N
1520	225005	Ahmed Osama Gaber Abd Elmageed Salem	225005@eru.edu.eg	$2b$12$uzaZoEnjJu.DAb9a2SLJ9OUHdaILFYiXR3NTGsARl8qDl4XJDB57C	4	STU	Cyber Security	t	\N
1521	225009	Noran Mohamed Atya Mohamed Atya Khaliel	225009@eru.edu.eg	$2b$12$OjzWGVoE8YWuPBhXMDjMwuivIooL9OdQNrUEDJ2F6VFx62bfkyU.S	4	STU	Cyber Security	t	\N
1522	225011	Rahaf Ibrahim Mohamed Abo Elsoud	225011@eru.edu.eg	$2b$12$0VWP8DfPMLf40.3cLv0oVeB0WOHMF40026jXKYF4HRovvg.JTzThi	4	STU	Cyber Security	t	\N
1523	225022	Mohamed Saeed Abd Elhameed Abo Elhassan	225022@eru.edu.eg	$2b$12$NuueRlJGYBa5WQCXk9S1POGJ6IsweyJlH7iSD7MtoVSMPzV2O8B9.	4	STU	Cyber Security	t	\N
1524	225041	Eyad Ahmed Mohamed Abo Waly	225041@eru.edu.eg	$2b$12$1xKrjRlXZg0xss7dJjU29OqcsRkz3.REJPycEeYdYgLtZkuuu6VZ.	4	STU	Cyber Security	t	\N
1525	225042	Malek Hossam Eldien Farahat Ibrahim	225042@eru.edu.eg	$2b$12$Hd1Hc9g65ZX8gv8SFM.Q8OJsKzo5kytW1e108xh9NL1iYz/eVzwiy	4	STU	Cyber Security	t	\N
1526	225044	Farida Mostafa Mohamed Eissa Eissa	225044@eru.edu.eg	$2b$12$d0f2XtMf2OMU1v.z3sySO.H9uKMsoMO/DZDBSWR4/RIH7ZaYcHEYW	4	STU	Cyber Security	t	\N
1527	225050	Hossam Farahat Ibrahim Farahat	225050@eru.edu.eg	$2b$12$8I0NXR.YMh5tUkR1Vub/R.zLaC9zwyNdHezoqAo469KkmYeTprWlq	4	STU	Cyber Security	t	\N
1528	225080	Nada Mohamed Ibrahim Abdelhamid	225080@eru.edu.eg	$2b$12$4AKgf3yqOcMDGcwjQbI7XOPea/g9eDEkhW/hyqwAYGOTMDdKHPQMC	4	STU	Cyber Security	t	\N
1529	225083	Mazen Ashraf Ghareeb Elsayed Fayyad	225083@eru.edu.eg	$2b$12$4yhUa95s1uudR7HHIJOr3ev9VxThUBnN5o3JAD33eINvrdpp/eCam	4	STU	Cyber Security	t	\N
1530	225084	Nader Waleed Mohamed Elsayed	225084@eru.edu.eg	$2b$12$wjioefSA8Y.9tCsonzn5VuLh5SkUaodHJNQYtuFSMaO04hBu5JuFG	4	STU	Cyber Security	t	\N
1531	225085	Omar Mohamed Abdelmoneem Emara	225085@eru.edu.eg	$2b$12$hjzLeNN0FDZ3LLSTDBc50OhNLJjIxL//T3uP4FV5qbf0hSqH0AF.m	4	STU	Cyber Security	t	\N
1532	225089	Ayman Badea Mohamed Badea Mohamed Attia	225089@eru.edu.eg	$2b$12$KJY9ICwmzWuFAZ6JboPZfOLmEDUIDPk2iozxnu/JVJweu3E6MaE..	4	STU	Cyber Security	t	\N
1533	225124	Nouran Tamer Mohamed Salama Ahmed Elshaer	225124@eru.edu.eg	$2b$12$BE51rnpRAQGwSKRz6a0YbuzV2l212lXZlpCi7EQyqL7Rt9xdMIcby	4	STU	Cyber Security	t	\N
1534	225143	Daiana Michael George Lamie	225143@eru.edu.eg	$2b$12$xhIstZxhHCU7H9UJUi28PO5ir5hnfmAJpXMNL3rphsY0PfJud8k2S	4	STU	Cyber Security	t	\N
1535	225145	Ahmed Ehab Ahmed Afiefy Ahmed	225145@eru.edu.eg	$2b$12$KmzvQS/h7p5TAeyR242GR.mw.iJYiJkDCuGdDlnBXJR5SavTQvIJi	4	STU	Cyber Security	t	\N
1536	225162	Sara Attia Najeb Bayoumi	225162@eru.edu.eg	$2b$12$KeqRlJhS0aVD/RpeZD8T8O..eozZ1wdY/BVnzd1mUyf9jEcDy/Fd.	4	STU	Cyber Security	t	\N
1537	225174	Hazem Yasser Hossny Ali Abdelnaby	225174@eru.edu.eg	$2b$12$95wkK6hJBzTNNtl0IGjobOZ9H3ozVDOIWxkHC..xWNyW5nvyvKL1.	4	STU	Cyber Security	t	\N
1538	225181	Omar Hatem Mohamed Elsayed Taha	225181@eru.edu.eg	$2b$12$oSd7flxBes49m/bzFRHGVO6v3zz25iEB3DNO6k5Qsclw92pfF7hsm	4	STU	Cyber Security	t	\N
1539	225188	Ahmed Baher Saber Hassan Ahmed	225188@eru.edu.eg	$2b$12$ZdCbaf1Vic9YOH54lht5heyUMLISiuAdY9aT3Gx2WZGzsTNy3op8G	4	STU	Cyber Security	t	\N
1540	225211	Mariem Ahmed Elsayad Salem	225211@eru.edu.eg	$2b$12$u1q0gp8fBaVxtqLjiRC0Zexx.HNYipZlVXMjbsaimsqNYYX4tZ1h6	4	STU	Cyber Security	t	\N
1541	225216	Kareem Ahmed Fathy Elmahroky	225216@eru.edu.eg	$2b$12$1CP871RnoV.3LBwBS7dxqOw.GGz9MI3dfw0/S3TrMVh9X76AmrP3m	4	STU	Cyber Security	t	\N
1542	225220	Mohamed Ahmed AzzelDein Osman Mohamed	225220@eru.edu.eg	$2b$12$ecfr0CwO5DdqCdvi3Ds4XOn0qf14rtpLdZgMW9MU7exIwys3H5wwu	4	STU	Cyber Security	t	\N
1543	225223	Romaissaa Khaled Mohamed ElSayed Moftah	225223@eru.edu.eg	$2b$12$wYXh4kPKQanj0bQ2m/MZdOOVZOFn07TUvWsPYdKtsCf3MAJZDJue.	4	STU	Cyber Security	t	\N
1544	225245	Farah Elsaeed Mohamed Abdo Ibrahem	225245@eru.edu.eg	$2b$12$rb.hqKJlJ55MlvIcqvSHNeR77NRSRw1slhP/aeaw8k/AAxa8UQpvy	4	STU	Cyber Security	t	\N
1545	225250	Samia Mohamed Gamal Eldin Mohamed Kaleel	225250@eru.edu.eg	$2b$12$5.jQ6qQ9mrdRgiD7xFEzKenCX8BWvt1n0ircfzKRXpbrsPYby4bS2	4	STU	Cyber Security	t	\N
1546	225265	Bassant Hassan Salah Hassan Elshibly	225265@eru.edu.eg	$2b$12$Sq5zRk6A5LrX9uKzRMRwreB3QSypIOFmcuIpvmgK3VKUTzj2I0aCy	4	STU	Cyber Security	t	\N
1547	225271	Zeyad Shaaban Ali Elgezawy	225271@eru.edu.eg	$2b$12$.USFDtw8mquYcpJA9GzNtOsuT4QtlbGhQhU2MnxUA.v/JokJejs/.	4	STU	Cyber Security	t	\N
1548	225273	Mostafa Abd Elmenem Elsayed Mahmoud Elkhadrawy	225273@eru.edu.eg	$2b$12$nadXEdDE5GVsQqA9awuGOu/a3GFka/WEIl5umBRnA73bbeBos6kEu	4	STU	Cyber Security	t	\N
1549	235064	Mohab Ahmed Ebrahem Khalil Bahee	235064@eru.edu.eg	$2b$12$CwXw5nJoVMB7m.g0j.gBoObgw5DbpVLxw7yXNYqDgNuXp0yFzM0E6	4	STU	Cyber Security	t	\N
1551	215201	Abdelrahman Basyouny	215201@eru.edu.eg	$2b$12$0p6Wi9Rpfcmr0GldcMX8nuRuGlRC8UlN4ot.gF3GBFQYJhFrZOvGa	4	STU	Cyber Security	t	\N
1552	225157	Saif Mohamed Galal	225157@eru.edu.eg	$2b$12$FXtGY6iXK6Ix0Hs41ql27.j1bx2UIXi7d2c1n7mc6EgRODeATCla6	4	STU	Cyber Security	t	\N
1553	215155	Mohand Walid Kamel Ali Ali	215155@eru.edu.eg	$2b$12$ORKG6DakYmFvXuVV1kLrju/k95/CvDvv0VE4my.vfLcsD29mW2Ho6	4	STU	data science	t	\N
1554	225006	Hamed Gamal Hamed Aayed	225006@eru.edu.eg	$2b$12$rroLdntm0VcIswBHU.ey5erxn2Tte42oiSqIKdLwPKCQJ8jAFppXS	4	STU	data science	t	\N
1555	225015	Mohamed Hazem Roshdy Mohamed Saleh	225015@eru.edu.eg	$2b$12$Vx5e1cqLdktcQHLaxgkY0e5c6XZ5jt45DGQXK7XD8Wj3TtJBe5sda	4	STU	data science	t	\N
1556	225017	Maryam Mohamed El-Sayed Madbouly	225017@eru.edu.eg	$2b$12$P/WMNuxU9F2AqYojyk6.0el0SJe5coCTGKC62eG2QHRwm59BOvAwq	4	STU	data science	t	\N
1557	225054	Menatallah Ayman Abdel-Galil Mohamed Hussein	225054@eru.edu.eg	$2b$12$LJE9CMZ20cf6IJ.DBRnVPO0B0uzeWOasWFgYkvv4gha8gP.ZMEhNG	4	STU	data science	t	\N
1558	225065	Habib Medhat Habib Fekry	225065@eru.edu.eg	$2b$12$aXIXTZr81If9a62ThlMsr.Y2WEJFRHok37ReEgC9N.uKSfuJs6ppy	4	STU	data science	t	\N
1559	225071	Youssef Mobasher El-Sayed Hassan Mobasher	225071@eru.edu.eg	$2b$12$IznYLvp3qPonqRyNKiSw5uRX2aD2RjTw71Z.b4lWYAfE7TmjUQnHu	4	STU	data science	t	\N
1560	225074	Ahmed Nabil Mohamed Abdel-Khaleq	225074@eru.edu.eg	$2b$12$ACoup8dA6bYsPqYfF.lP8eNIBFkhK1oPzi5e802CAlGCQq/5jS3G6	4	STU	data science	t	\N
1561	225076	Karim Hossam Mohamed El-Sadek	225076@eru.edu.eg	$2b$12$fwvqjb7mB6p.n78j4/VYSOmaqy/.OgrC9mjaporNgosl8wyNywRCS	4	STU	data science	t	\N
1562	225078	Mohamed Tarek Awad Abou Hassan	225078@eru.edu.eg	$2b$12$d8M6VXmjMxWmjCIZxq6A5ea48X4q0f1GWPFZFuO3f613D6ukBASkm	4	STU	data science	t	\N
1563	225081	Ahmed Reda Ahmed Fekry Ibrahim	225081@eru.edu.eg	$2b$12$w.bejsL5DR9mWfZWstfbTOH/7Z6q45e3Cgz4agxlanl4t4ovh.15K	4	STU	data science	t	\N
1564	225101	Nouran Tharwat Assem Shaker	225101@eru.edu.eg	$2b$12$aTU/7aAZylwKv9DTzZu6Su7k8kdgs/2wykITgn8kbk47ueXROSZ7O	4	STU	data science	t	\N
1565	225149	Omar Mohamed Yehia Mohamed Ahmed Osman	225149@eru.edu.eg	$2b$12$UoyBpxeHh5eTMr/MvWaEuus2AmCFwSr/Xe5MUWokiCZDza9GVFq8S	4	STU	data science	t	\N
1566	225159	Ahmed Nady Kotb Abdel-Azim	225159@eru.edu.eg	$2b$12$CRhmnfE3dZCcQFZTwr.QReBOLpRSU5v4PThQQ0ON8l1I/P3wTXf5C	4	STU	data science	t	\N
1567	225225	Ziad Ahmed Salah Ahmed Ayoub	225225@eru.edu.eg	$2b$12$c/bFm1s4Q84UvpBPneUSZ.VcxUv.vMGngRdif.Ee2NIO1RWRLKZLu	4	STU	data science	t	\N
1568	225253	Shaima Mustafa Suleiman Eid	225253@eru.edu.eg	$2b$12$8dajUPqShaOY0wXHAEH.recpEepgFKe/AWP8Gm6cdQzGdoTmbZtSK	4	STU	data science	t	\N
1569	225263	Mohamed Khaled Ahmed Mahmoud Mohamed	225263@eru.edu.eg	$2b$12$uF3zARZH/RagjyFCuergpeg2LgSiO.Zj9dsxFi6/IynmyPfQWbveu	4	STU	data science	t	\N
1570	235465	Ziad Ahmed Mohamed Tofik	235465@eru.edu.eg	$2b$12$VwlROTdmxrFsMqMrs/awMe2YpCXezkicpvtclyySXGocYex5AEfzu	4	STU	data science	t	\N
1576	255281	Fatma Ahmed Mahmoud Ali Eladgam	255281@eru.edu.eg	$2b$12$l29l8hDCYaI9PJiweHvs8ObrBxhqTrfUXJJGeWh0Audy1DMkRF9pC	1	STU	general	t	\N
1577	255284	Mohamed Ahmed Mohamed Abdallah Elsayed	255284@eru.edu.eg	$2b$12$O6FNJlBGuni1.Uu5lxEz..Jg/nAe9kGiBJ8FIO2OrIF7ehhGsYsnW	1	STU	general	t	\N
1578	255286	Mohammed Mostafa Monir Mostafa Ayad	255286@eru.edu.eg	$2b$12$aeJblw/2dzfqXDJo68FA9e5XY2/anTWcaoqckl34uYKpvRrcgaJ.C	1	STU	general	t	\N
1579	255287	Hla Ahmed Mohamed Elshafey	255287@eru.edu.eg	$2b$12$nhWei0x6kVlxid8quDlViegkI18vDqdjMrNbyZIdEkYe4RHQsqdHy	1	STU	general	t	\N
1580	255288	Hisham Sherif Khalifa Abuelyazid Elsherif	255288@eru.edu.eg	$2b$12$PQq0hUDdn.5vokqvY3Q7seIgv12g12N9Cy002p4j5ZcLAQrnoWMwi	1	STU	general	t	\N
1581	255289	Rewan Refayi Mohamed Sayed Koto	255289@eru.edu.eg	$2b$12$Ll7zYccx8zJdFcSnuDUb2eIq0Zpi/OWAYVNoVeIkWf/FFfyr2bmby	1	STU	general	t	\N
1582	255291	Renad Osama Said Abdo Ismeal	255291@eru.edu.eg	$2b$12$ACl9aJpRMCQcfrwR/1ra3.ZlBY0Bkz2XkP.Wft48mD.B/xUnlI7Ii	1	STU	general	t	\N
1583	255293	Abdallah Ayman Ahmad Abdelmawgod Gohar	255293@eru.edu.eg	$2b$12$7AF5oMXhelt9YyY4Zd6jVeiMnHTfw3GXf4cAiOs4BFPtR7yGdG20G	1	STU	general	t	\N
1584	255295	Justin Joseph Edwar Michel Gayed	255295@eru.edu.eg	$2b$12$GfD.sHaSEOn2RL1agmKDC.H0Bz3OFEAnPAe6yCnS2AxO1TTESy3Um	1	STU	general	t	\N
1585	255298	Ahmed Fekry Abdallah Elgarf	255298@eru.edu.eg	$2b$12$EibCOnbdH1QqFb7eL339iuI1FS9hSRue46GBE93TaMSjsMR6A1tP.	1	STU	general	t	\N
1586	255301	Mohamed Mostafa Fazaa Ahmed Mandor	255301@eru.edu.eg	$2b$12$Y6Q97hRh.7EzrTeyA2B9auxeY0TimQih3JYksm0Tyzf3MkUHHJyzS	1	STU	general	t	\N
1587	255302	Yousef Mahmoud Yousef Mohamed Mahmoud	255302@eru.edu.eg	$2b$12$PgLvapyGRf5OJMAJOU8P4OGEk0I/7CCoAXDypV6Gka4F0KdZ0pmGG	1	STU	general	t	\N
1588	255303	Ammar Ali Abdelrazzak Abdallah Eid	255303@eru.edu.eg	$2b$12$j8qz3pT/4XLJ4aMKiHKkX.F757NjHkl/f/Dhd5IqLdRfaYRz34CE6	1	STU	general	t	\N
1589	255304	Omar Salah Shehata Mohamed Shehata	255304@eru.edu.eg	$2b$12$wNs0Le7Qe6LbiIMSjG7SPOKFp3uzE0LITDWqzZ/scjKShHyp5WznK	1	STU	general	t	\N
1590	255305	Abdelrazik Mohamed Abdelrazik Abdelwahid Ibrahim	255305@eru.edu.eg	$2b$12$G1AVgqIZtvaXvKcA2SaB0eS4as9Hrs6IVudiYTApAWAURtvgoRd/q	1	STU	general	t	\N
1591	255306	Icen Haitham Mohamed Mahdy Abdelkareim	255306@eru.edu.eg	$2b$12$zz4H6anGA1Ug1s2CE//rmOV4eNhNOYc2y4U5EVBHsWKqFc1wuxA4S	1	STU	general	t	\N
1592	255308	Radwa Abdelhamid Derar Fathallah	255308@eru.edu.eg	$2b$12$yAQnubgsQB/Zp2UHGZdQCu9PZc6Xdkub1jTF9xRGk7qcue0LU91AC	1	STU	general	t	\N
1593	255309	Mariam Taha Zakria Aboelmakarem Elsheik	255309@eru.edu.eg	$2b$12$FvsCmu0YTTALFPy.L1UrKex8wLjCmfth0/fQtGkdO6eOZP4onrFfe	1	STU	general	t	\N
1594	255310	Zeyad Mostafa Farouk Mohamed Ali	255310@eru.edu.eg	$2b$12$.ayBlIfH0v44tghZPE5K0eiLA5IOjmRWnPtwgksAN5I/cVsoewdfK	1	STU	general	t	\N
1595	255312	Youssef Alaa Talat Ali sayed	255312@eru.edu.eg	$2b$12$xoq8/40b/8rNITPexuj5XeRYSin.cHlH39AHm5.Z5ShQmNmbqlqOO	1	STU	general	t	\N
1596	255314	Khaled Waleed Mohamed Elshahid Abdelmawla Mosa	255314@eru.edu.eg	$2b$12$7OtRgp.8QSsfMZvsE5z4peNBqsbr6A9vbZnQgiJbU7oO0fGbYI.oq	1	STU	general	t	\N
1597	255315	Esraa Tarek Abdelall Abdelwahed Mohamed	255315@eru.edu.eg	$2b$12$bhJzi8bu0Yi/meanJKMQseirYibzjvS/tC4X/txlQhjGjKqCIFSkO	1	STU	general	t	\N
1598	255316	Mouhab Ahmed Hamza Ahmed Alashmaye	255316@eru.edu.eg	$2b$12$YZhmhfHkYVGSLo1/3dHIh.Lox7PVnw3DW0AVcxtReNwXMBgn.Cv/m	1	STU	general	t	\N
1599	255317	Menna Allah Ahmed Mostafa Zaglool	255317@eru.edu.eg	$2b$12$NpiBJPFcBm1NelWLboNuLesmTUkFu8AV0JDFSLcs3Ck8hIqDIkAEG	1	STU	general	t	\N
1600	255319	Abdallah Yasser Yahia Abdelsadek	255319@eru.edu.eg	$2b$12$q9oKjEo3CZuUPCQICzABreRNzUU6fE.oCMkxt3G/.ds8oz6rnoeuO	1	STU	general	t	\N
1601	255322	Mostafa Abdullah Soliman Jad	255322@eru.edu.eg	$2b$12$AvWBuwj1Afeo5oGuRIYeIuKpfMyYKE3MCMQ5ir4VOSEUTDYnBVQey	1	STU	general	t	\N
1602	255324	Kerolus Asfour Lazme FaragAllah	255324@eru.edu.eg	$2b$12$YST9ttjjXUyOo/wUl3PZNeSzo9PQUI23ioy4OtF/nob9Vbj0cNOPa	1	STU	general	t	\N
1603	255325	Habiba Amr Gharieb Abdo Abdelhafez	255325@eru.edu.eg	$2b$12$md8wQ3Suu.sHvPRlfNkKru6cJuZZoedtrUqmE7OtUQXiGhqdYFF3O	1	STU	general	t	\N
1604	255326	Dalia Osama Ragab Allam Sayed	255326@eru.edu.eg	$2b$12$e5tf3AooK1DiuKLTGnES.OEBqlfSSqX3BoC3WEJUoVnoei.3NNyJ6	1	STU	general	t	\N
1605	255327	Jana Ayman Kamel Gadallah Abdelkhalik Ewis	255327@eru.edu.eg	$2b$12$QV1gt.2QJFerHH.B4cFCKO0Mc9HzdQaZ3IcAbWIUPQypLGMQT1UZ6	1	STU	general	t	\N
1606	255328	Philopateer Tarek Felly Nabeh Saad	255328@eru.edu.eg	$2b$12$eyGfVd41dwQPDqB7IrDWP.NMSJELwPYlKsPHYAqgpzghjajbY9BVC	1	STU	general	t	\N
1607	255329	Adel Mohamed Adel Mohamed Ali	255329@eru.edu.eg	$2b$12$Lsh1H16FF088ov/QnT9fn.yVAcn9Ey/vxq6upnfIdYYJrkFETouT2	1	STU	general	t	\N
1608	255330	Marslino Ryad Ashak Ryad Awad	255330@eru.edu.eg	$2b$12$APrHf5trbti33J/ZwNAoZ.Sg8ixHLCp7DhfIdKYBMuWI6jhAu0xKm	1	STU	general	t	\N
1609	255331	Omar Ahmed Mohamed Ahmed Abdalla	255331@eru.edu.eg	$2b$12$CkKyfWBMynB8t/MTljrtvOgBI/FYRXvZ5WDaYiL175zjGL35V/yVW	1	STU	general	t	\N
1610	255333	Faten Raouf Mohamed Zakrya Abdelsallam Mostafa	255333@eru.edu.eg	$2b$12$8mwxcozTA3U5O1/RxnEpou557nQq9ZThZ5r3X93GBIaCgUKsRnsGi	1	STU	general	t	\N
1611	255334	Mina Walid William Birusum Atallah	255334@eru.edu.eg	$2b$12$l28dwrwLfjZDDMEjPnGXt.d3DC33odbTIpmLIMCYdfPt8zCVTXT52	1	STU	general	t	\N
1612	255335	Mahmoud Bakry Hassan Mohamed Haggag	255335@eru.edu.eg	$2b$12$wbyjO99p7/mAlep6n1GDnup2.cWr79TYBK.kWC5qiUDajXKPkl1Oa	1	STU	general	t	\N
1613	255336	Ahmed Emaad Hamdy Mohamed Nasr	255336@eru.edu.eg	$2b$12$wmAsJoB1DhMGBmA/4R9bo.CZvnr4RTO69M12AJ3eX3HYt6Z1xcWba	1	STU	general	t	\N
1614	255338	Malak Ahmed Yahia Abdelmonem Elshorbagy	255338@eru.edu.eg	$2b$12$n.0SIbe6WL4B3UaCVq4G/epjdU3xycoBXV9.uB1cEeDiiyC0mbTNG	1	STU	general	t	\N
1615	255343	Abdalrahman Tamer Mahmoud Emam Sayer	255343@eru.edu.eg	$2b$12$9DQJ1ZJptL4tONIwhguT1eRD68sDcHwE8tTEQrj7.DdHwcihSvHi6	1	STU	general	t	\N
1616	255346	Mahmoud Ahmed Samir Afifi Abdelwahab	255346@eru.edu.eg	$2b$12$u1h320keHn6fKB8UCDS5s.hxCkrgTe1pwVytE7yKWmtcqK70ws28q	1	STU	general	t	\N
1617	255347	Alina Tamer Adly Aziz	255347@eru.edu.eg	$2b$12$8Wdwpo5Lo9qR3esfmOriguDpbr/2EBfXUmlQdWqjAcT/kqxDdckRm	1	STU	general	t	\N
1618	255348	Mariam Tamer Mohamed Azab Ahmed	255348@eru.edu.eg	$2b$12$XdClIBnYHc1esxCgTGljXOkjemSZKmBpjT1fSsxnMGvDauUB9HVQC	1	STU	general	t	\N
1619	255353	Ali Alaa Ali Zaki Mahmoud Amara	255353@eru.edu.eg	$2b$12$TJT2S9pqYwmtXDqCzLrmh.ISGMA8GZkQPNp0sM426ns6pwbf0fA2G	1	STU	general	t	\N
1620	255358	Alyelden Hossam Ali Omara Mohamed	255358@eru.edu.eg	$2b$12$xqzU8fVGxPWpHBGajpvX7u2s1Ej5cYv.MURxjEpNdrpChhtkP8k.6	1	STU	general	t	\N
1621	255359	Ahmed Mohamed Said Ahmed Talha	255359@eru.edu.eg	$2b$12$OvNDrtRmaoMoAgu9w7Y8se/SaLBGUAEm1DoCFPDxpek/b.G9Gd7Uy	1	STU	general	t	\N
1622	255360	Aya Mahmoud  Mohamed Sayed Radwan	255360@eru.edu.eg	$2b$12$ZTr2Mien5avPtBusI5qWyeAg3um52IlyOOQzkDxrJR4ECzJRpMT32	1	STU	general	t	\N
1623	255361	Moaaz Bahaa Baiuomy Ismail Ahmed Salama	255361@eru.edu.eg	$2b$12$VJ6F5Jy7i4TzbEeNZdoSH.cArXna7My/cLxEuFKBvpHSP/P2ragPy	1	STU	general	t	\N
1624	255362	Badr Ahmed Abdelhamid Mostafa	255362@eru.edu.eg	$2b$12$I24WlDP8iyzbK87Pv7tpNOQzKprh5PyZAbefUK0d3QUjq1xIYpnqm	1	STU	general	t	\N
1625	255363	Ibrahim Mohamed Ibrahim Abdelsabour Mohamed	255363@eru.edu.eg	$2b$12$Fq8Tb2V65RzIjjUS5WQsAOkY.kts3KRFbkGx6KsXMBZr3E9zfri06	1	STU	general	t	\N
1626	255366	Omar Tarek Mohamed Ebrahim	255366@eru.edu.eg	$2b$12$qpZ9NvGo8AQEXUZfSKhzpu07N70kU4WIpWQ.I3lJoVO4gJPNl0/7i	1	STU	general	t	\N
1627	255367	Abdallah Ahmed Mohamed Mohamady Whedy	255367@eru.edu.eg	$2b$12$vmcBFLViGS2PEorKtNTBJuLxkm.pRFlAX6f7/OoY2Dwigtl3YCiJK	1	STU	general	t	\N
1628	255368	Mariam Ahmed Mohamed Abdellatif	255368@eru.edu.eg	$2b$12$GlF0H75xxdxm4rXipuHhtOm8gw3m8bidtjBrkbiZ5AbZeyj/z9k.y	1	STU	general	t	\N
1629	255370	Jumana Saleh Samir Saleh Fahmy	255370@eru.edu.eg	$2b$12$LMI7jp2mFqx8ugxSbJ3mI.v/sukVH6e/nnCoih4TwAPpWXEzOys9.	1	STU	general	t	\N
1630	255376	Mayar Ahmed Hamed Abdelrhaman Ahmed	255376@eru.edu.eg	$2b$12$w5Upizjml9tXzV3W6pU8UOPsN4fjkDGQBQulrLnU.6ZrpAY5wfD46	1	STU	general	t	\N
1631	255380	Omar Ahmed Farouk Zakaria Darwish	255380@eru.edu.eg	$2b$12$/RI5ftRwMYMurOJwR4sXduY3SZ9WUZPsi6RbwfdaL0W3Wk9BTWJGq	1	STU	general	t	\N
1632	255381	Ahmed Ibrahim Haroun Emam Khalifa	255381@eru.edu.eg	$2b$12$FMcgG57DNLWhcnDrWaoBJ.z4IRMjEHVWOcgL/NYPDbpG5Jx.dTHA6	1	STU	general	t	\N
1633	255383	Mohamed Marei Mohammed Nour Abdel Aziz Salem	255383@eru.edu.eg	$2b$12$clE1KN9YPY26qnR22O9pR.dWVJ2NzTuQkLVFdTZHvhtDzMTuhyTaK	1	STU	general	t	\N
1634	255386	Malak Abdelhamed Ahmed Abdelhamed Elrefaey	255386@eru.edu.eg	$2b$12$DIk5jsHMH4590zy2ZytAnuYUXsGWxKbpztDRHjP76/BtcRlA2Avt.	1	STU	general	t	\N
1635	255387	Malak Waleed Abdelfatah Taha Yusif	255387@eru.edu.eg	$2b$12$3aumkilv.tnDGlp.cO52SOfirWaUBjFW3Mb.5RoGY9bAO4l1UCvIW	1	STU	general	t	\N
1636	255389	Abdelrahman Yasser Labib Elbarbary Khater Khater	255389@eru.edu.eg	$2b$12$YnIw.ADKeWzEZgmpJNNa4ufX5sdsNb/OWEhfSCGcUb51NcZ3OFIDa	1	STU	general	t	\N
1637	255391	˶ଉ Abdelkhalek Ashraf Abdelkhalek Abdelwahid	255391@eru.edu.eg	$2b$12$dsddxwnSx8dDJmTN3/zDwuhMoe2NZHYMaEOgx2hlX.K6RF6qRKbRa	1	STU	general	t	\N
1638	255392	Ahmed Mohamed   Saeed Mohamed Mahdi	255392@eru.edu.eg	$2b$12$UN/..3fsEpjuOFk0YiszJODcftrjUnvWFlZzja.p7e.q33W.Eo6Uq	1	STU	general	t	\N
1639	255394	Abdelrahman Ahmed Mohamed Hassan Wasli	255394@eru.edu.eg	$2b$12$F1e/IGYPaT5lXEO7HOZO5.fV1CLW6vhwDTXU0bJfnfI5Sl9jEE6Q6	1	STU	general	t	\N
1640	255396	Esraa Ahmed Abdullah Al-Qurashi Ahmed Raslan	255396@eru.edu.eg	$2b$12$By17M4DC3EnadGa6qCtTjeZz6madDjA1sbXfSdfFVT0kGp7WVj3re	1	STU	general	t	\N
1641	255398	Yassin Mohamed Hussein Mohamed Moktar	255398@eru.edu.eg	$2b$12$Dbf/VDrMbNQ28e4DXyju8.1ACl3cGN3KQxA0ARN51geVprSkExYCK	1	STU	general	t	\N
1642	255399	Mohamed Mahmoud Alshahat Mahmoud Ali	255399@eru.edu.eg	$2b$12$k3dS5VImnrvzCoIj11JjiuCfu4p.5W4Ps2UZrVxMQT.DtAWSihP.2	1	STU	general	t	\N
1643	255400	Yahya Mahmoud Ismail Mubark Ghanim	255400@eru.edu.eg	$2b$12$NKseqpsqmUfc.sUA6w4al.h7Fe40Rb./.Iz/2tlW3TycyNSq8oyVC	1	STU	general	t	\N
1644	255401	Nour Mohamed Emam Ali Darwish	255401@eru.edu.eg	$2b$12$52.kD2/FafYfQCoqAAfD9upExaq6qrEOZuL9yKFtpP53hv4CjNmEq	1	STU	general	t	\N
1645	255402	Menna Khaled Abdeltawab Abdelmohsen Mohamed	255402@eru.edu.eg	$2b$12$lWvVEmmHXxnzcEXcMsB7QeCEVzLRDcK0AvNqa3jC48/ggbh/7AHCC	1	STU	general	t	\N
1646	255403	Omar Yasser Ahmed Mohamed Hassan	255403@eru.edu.eg	$2b$12$WCEAEc2MhROoeABGE0OsF.KxaBnpSBdtYj5dFjWrNxGz5FUp08KtW	1	STU	general	t	\N
1647	255404	Ahmed Reda Ahmed Abdelzaher Hassen	255404@eru.edu.eg	$2b$12$5kdQEet6IyVBL0.CY9FDQON1JVC7.4vx7uO3pxOsOfvNlYAhqY632	1	STU	general	t	\N
1648	255406	Sarah Mokhtar Mostafa Elengebawy	255406@eru.edu.eg	$2b$12$WpLZgbGVsnf1xoH5hHq6rOfi/5IpndMH.JPCDRcmjh00JShfkoUO6	1	STU	general	t	\N
1649	255408	Mahmoud Ali Elsayed Ibrahim	255408@eru.edu.eg	$2b$12$CYaGUsfQXY9M7RbrmQVQp.T4qu5Tl/zxTAtfhf.k5RaoEn6Fyq3RS	1	STU	general	t	\N
1650	255409	Ahmed Hany Sawy Amin Hadyah	255409@eru.edu.eg	$2b$12$i6lTfXiibsKjnkDIKXScqeNEwqUpoPKzCgHK7iAMRgWHYnRPiJmVe	1	STU	general	t	\N
1651	255410	Haneen Tamer Salah Abdelhameed Abdelrahmin	255410@eru.edu.eg	$2b$12$jx9xZpefeGNSSZtGLHK5n.C8/R391sffm5.7usRuHFkKRyxY7lVDm	1	STU	general	t	\N
1652	255411	Malak Mohamed Mostafa Amen Abdallah	255411@eru.edu.eg	$2b$12$aYhQ5by6vuNZm873rVPFBOPp.9vgy/C4gpoEtzOmCk8PknfFyNEyK	1	STU	general	t	\N
1653	255412	Basmala Hassan mohamed Hoseny Tolba	255412@eru.edu.eg	$2b$12$gpH/AX9t3fCUFNwzrH148uBgNR.JXqFCNPd5fTFOF8aFAnMwYfOAO	1	STU	general	t	\N
1654	255416	Ahmed Samy Fathy Hassan Mousa Makled	255416@eru.edu.eg	$2b$12$3l1/L6E50xjyWx8wiD.jQec3bhHhDJF5wYY6CobGihuMxnujyovh.	1	STU	general	t	\N
1655	255417	Mohamed Waleed Mohamed Abdelwahed Ibrahim	255417@eru.edu.eg	$2b$12$2UjL4wiH1bmgBXq3soMBX.JIt3qK4ZNL6CPj8t4OYrm1xp9wSkt66	1	STU	general	t	\N
1656	255418	Ibrahim Mostafa Mahmoud Mahmoud Ibrahim Eldaily	255418@eru.edu.eg	$2b$12$68rBlcfE1GQVUXajvekRxOOgWMK5nNALtMTlYN/q6KzbeSwD5w5ia	1	STU	general	t	\N
1657	255419	Roaa Emad Hamdy ShamsEldin Mohamed	255419@eru.edu.eg	$2b$12$uDpr3jFfPEpnQq96cSKg4.66lCI.eIkpmj1vXumE3VW1PAjiRgeT.	1	STU	general	t	\N
1658	255420	Hamza Mohamed Ezzat Omar Meckawi	255420@eru.edu.eg	$2b$12$5Lk3.PY/5BJbR4fuFIL17uEN.3WmEnwcwLpjsl1x6GzW65xltPSq.	1	STU	general	t	\N
1659	255421	Ahmed Mohamed Adel Mustafa Hussein Al-Baroudi	255421@eru.edu.eg	$2b$12$6rMM0BbuwVi81nropFA/GOLTGxIh2bEtYe6e0iX.XAXjSarYr4aSS	1	STU	general	t	\N
1660	255422	Alaa Abdullah Ahmed Abdullah Ibrahim	255422@eru.edu.eg	$2b$12$67tUeOhlTEaMzTjOS9nbWuU0MyJ7KY2svaBUMqfATWW2S.j0LdUGe	1	STU	general	t	\N
1661	255423	Mazen Ahmed Ibrahim Ahmed Mohamed Ismail	255423@eru.edu.eg	$2b$12$.Wb7wxfTR7EpQtXAGdcIKesaN8coHNT7vD20wXR3rIr4QF0UppyfG	1	STU	general	t	\N
1662	255424	Omar Ahmed AbdElkhalek Mouawad Hassen	255424@eru.edu.eg	$2b$12$l2uy4ApzL0nIC.0Cs6IHv.rQmsqJmdfkAHp1OPqR8EYMjpFtiDc.O	1	STU	general	t	\N
1663	255425	Ali Moataz Sobhy Mohamed Saad	255425@eru.edu.eg	$2b$12$SLJ6y2yMufeFI5wO6S2aNescCT.UxbmsJuUM4Gkid59TDDZBTfj.e	1	STU	general	t	\N
1664	255428	Laila Waleed Mahmoud Ibrahim Mohamed Elbaqairy	255428@eru.edu.eg	$2b$12$VWxjQiTZyVBwKCR5.Hfz8OUqEf3MmWohb6nmVE/lvLS7Es4uMFCH2	1	STU	general	t	\N
1665	255429	Dawoud Ahmed Dawoud Mohamed Ibrahim	255429@eru.edu.eg	$2b$12$V8riQ4aIYXDZtbFz/3vKzutGT9RJC0A8bmh6FQHv0MF.bXjtplnGe	1	STU	general	t	\N
1666	255430	Rowaida Ashraf Mostafa Ismail Hassan	255430@eru.edu.eg	$2b$12$vZ0qyiiV5PufYY2y/X4jDO7kg8qdtb.u3kzabWJoW22zP2ig7BSky	1	STU	general	t	\N
1667	255431	Marwan Mohamed Mahmoud Mohamed Mohamed	255431@eru.edu.eg	$2b$12$nig1ofSto4mparUMn3pOouknE0a4j7V6pW6kkaBAocgV/YnDzZoXy	1	STU	general	t	\N
1668	255432	Ahmed Mohamed Abdelmonem Ali Amasha	255432@eru.edu.eg	$2b$12$dzgB.xNYG38/G0Tf4ur1MOMMKZAvo8VynF3xmY73qKLqzWttlZKD6	1	STU	general	t	\N
1669	255433	Hazem Mohamed Ahmed Hussien Soliman	255433@eru.edu.eg	$2b$12$tRc61Fh/YlCMq/N.yC345OCiinE7pNeWmsde6ORLW8m9JDaS4fuQ6	1	STU	general	t	\N
1670	255435	Lana Khaled Mahmoud Abdelhameed Sayid	255435@eru.edu.eg	$2b$12$J8QnDhSYQE/wJSMLxM6LXejl6tS/dmYb2Q/CFva33bdRp9VVrKLzq	1	STU	general	t	\N
1671	255436	Shahd Khaled ibrahim Rashwan Ali	255436@eru.edu.eg	$2b$12$8eChOJM.mXSBw5swvCi4s.DTH.OrOTMnAu7bL2qjmCoTjrserHN/S	1	STU	general	t	\N
1672	255438	Mohamed Abdelhamed Elsaid Abdelhamed Mohamed	255438@eru.edu.eg	$2b$12$8W.6WNVYd2DM3NKWLMOaJuJe3DhIvsYPsv8MsieTtpUYC3s6jRukC	1	STU	general	t	\N
1673	255439	Shahd Mohamed Abdelraowf Mohamed Mansour	255439@eru.edu.eg	$2b$12$xq1Sfc2Q91ZICea.rMKWPe1PD3wtNciGOKdS6ekBEJZPz8GNvqV9q	1	STU	general	t	\N
1674	255440	Yasser Ayman Anwar Mohamed Ammar	255440@eru.edu.eg	$2b$12$Y2hdy9GT0WeaoRuGgz9eMuVsHXZEHyPaBoZm9dUdXnK.0NRVxNEWm	1	STU	general	t	\N
1675	255446	Ziad Ezzat Lotfy Abdelrazik Sayed Enba	255446@eru.edu.eg	$2b$12$kU4bNNz6u2vCVA7H7Nzy1eWsFiVJk3seKElqp1GbyevgUmAjd1xj6	1	STU	general	t	\N
1676	255447	Youssef Hamdy Elshafey Elsayed Shehata	255447@eru.edu.eg	$2b$12$VPs1wk5emrtbKfLCL6wB4uHTv6o.xXT1yEkhJ5yLoc7Yr6m8vZDTC	1	STU	general	t	\N
1677	255448	Hassan Sameh Kamel Osman Mohamed	255448@eru.edu.eg	$2b$12$p19cipcDZNsxqp65zEZ/o.aZAgYdorDUsCp/v2BQn1wVE/SZVWnzC	1	STU	general	t	\N
1678	255449	Malak Mohamed Said Ahmed Ali	255449@eru.edu.eg	$2b$12$9DG5LAe/g2nsTaXiNt21heEUHV/IfpsNOPzhC28fubZf5xCZEWGCC	1	STU	general	t	\N
1679	255450	Yara Ahmed Fathy Abdelkader Abdeljauad	255450@eru.edu.eg	$2b$12$75uaQATcgoS3V3cQqfWSAuxocLhndUlmmoc.AnSdWgHzoOnjPcNUC	1	STU	general	t	\N
1680	255451	Enjy Alaa Ebrahim Ali Attia	255451@eru.edu.eg	$2b$12$gJl8y48yepOwiT61QOO89Oe9FT5LhnqYWxgvZMq4G9g/GZGnsdY8G	1	STU	general	t	\N
1681	255456	Ahd Mohamed Ahmed Fouad Hussien Mohamed	255456@eru.edu.eg	$2b$12$cPRrb4I82673U7O.oT53Kup7AmB3.MrQUEAl2Qv39koDwDLMO.iXa	1	STU	general	t	\N
1682	255459	Gohn Ayman Samir Malak	255459@eru.edu.eg	$2b$12$Zr97frqHtZLzzbvQWC15WOOUvjCBb/AscplMOZnqzodFe.RyuI5Fq	1	STU	general	t	\N
1683	255460	Gannah Mohamed Ahmed Abdallaa Ahmed Eliwa	255460@eru.edu.eg	$2b$12$yT4chXJ2acgZFTX.aQC9FuUc79N6ZQKGh3JbAvdIF.J/UcXV6j0CK	1	STU	general	t	\N
1684	255462	Mohamed Hesham Abdelsalam Mohamed Mahmoud	255462@eru.edu.eg	$2b$12$6yU6C9UdwjX/CIyjY/7cJ.UrKb6n4PQXh.ZT0dpxh4ITjJu7NbRnS	1	STU	general	t	\N
1685	255463	Judy Medhat Mohamed Mohamed Shehata	255463@eru.edu.eg	$2b$12$pVKKC4pZr3tURUjSs98V4OPQxs0XiWcuu17XrrTxUSgrrWDKOQ5s6	1	STU	general	t	\N
1686	255465	Basmala Ali Mohamed Ahmed Saleh	255465@eru.edu.eg	$2b$12$WRG3rthZHQhSBDsWZJ.pne7pnOOUhkO4dmgeKtmGxgeXCuXilMp/u	1	STU	general	t	\N
1687	255466	Shadi Wesam Ahmed Mesilhy	255466@eru.edu.eg	$2b$12$m26vnOYP9dgDIOQgwfDHZOxgDCrWIQRaTJvMYDJnaKzlJ/Ez/Spo6	1	STU	general	t	\N
1688	255467	Mariam Ayman Mohamed Rizk Ali Hegazy	255467@eru.edu.eg	$2b$12$F13.4ELl9sJxBbP9oOcvAuBfgjXNZ/iePDYxWox7PXZVgtZoGFZ7u	1	STU	general	t	\N
1689	255468	Jana Waleed Mohamed Abdelwahab Abdelfattah Ibrahim	255468@eru.edu.eg	$2b$12$YZzOnC.BKgOSPG/ph9Q.4urClRJsJtM3LrMF3XLk7Ctjg9J9hs5aK	1	STU	general	t	\N
1690	255469	Mohamed Tamer Hosny Abdelsalam Elsheikh	255469@eru.edu.eg	$2b$12$b1aG/cXtP8tGCUE9LEl6KuuFsZ9JkNV3XD7yTnsp0ny8zTVTuKVDa	1	STU	general	t	\N
1691	255470	Abdelrahman Mansour Mansour Elshenawy Mohamed	255470@eru.edu.eg	$2b$12$a2kF4CsUkkGC3botr536S.QQvgPh6IP4sWzEKMPg1tb3VD4SQH7MC	1	STU	general	t	\N
1692	255474	Abanoub Amir Mousa Kamel	255474@eru.edu.eg	$2b$12$0iUnkgTU8CgFBnlJi/vOEeENuLuX7koenLbm2uXMJCAVqNFfBZ.VG	1	STU	general	t	\N
1693	255476	Abdelrahman Ahmed Mohamed Abdelhalem Essa	255476@eru.edu.eg	$2b$12$Omrl/WSRMP9ty/kBBdoGOOHjefugmKLY22cMBE4J1LaNGu5OifGvq	1	STU	general	t	\N
1694	255477	Abdallah Wahba Mohamed Ghamry Farag	255477@eru.edu.eg	$2b$12$tdih2Pk3Ax/kQIx799eexeDsPu27VzO.oZ/BoT5MBXW0a0jf9R486	1	STU	general	t	\N
1695	255479	Ahmed Abdelnasser Ali Helal	255479@eru.edu.eg	$2b$12$b0MAEv5R.1l4GoP46sEk0Oew7B/7lh3c/1cXGL/VQECvppJVJCJ5i	1	STU	general	t	\N
1696	255481	Saja Ahmed Elsayed Ahmed Mansour	255481@eru.edu.eg	$2b$12$Ws8KO1LnQ651tjFpkzQqvuVGsBdpNsItWzx1ZTw5ACQwsupQ0tdFu	1	STU	general	t	\N
1697	255483	Ahmed Mohamed Fathy Abdelshafy Abdelaziz	255483@eru.edu.eg	$2b$12$Xxhgg7.grBwuw/dxcC4.pOmcJhcz/pTf75Qc2LTe.ikc.JZQ4/Syy	1	STU	general	t	\N
1698	255484	Malak Sameh Abdelelhamid Mohamed Mohamed	255484@eru.edu.eg	$2b$12$SSC7ig7rd5MvsAdmJpHPse3IkHTCtSHR2BWNZLL/FvtBPzr1mBVlO	1	STU	general	t	\N
1699	255485	Ziad Mohamed Mohamed Al-Shawadfi Abdallah Salim Zahra	255485@eru.edu.eg	$2b$12$OYTdcsMG7ozGjtWSRyo3tuFqH1ypsgW6dzyY34/e.Aoj8.f3ykxn6	1	STU	general	t	\N
1700	255488	Salma Ahmed Mohamed Abdel Samee Moussa	255488@eru.edu.eg	$2b$12$QaaZ.XKCaRvI8mRenCHbL.FanEQsQn3S89.Ak7OjblQfUoDvNBMfO	1	STU	general	t	\N
1701	255489	Mohamed Attia Mohamed Attia El Sayed Attia	255489@eru.edu.eg	$2b$12$GgZPPtMb1TeDHhp1i1Omy.WuYzji90NCWWwuq2Rgp9N.zFMKEbmNC	1	STU	general	t	\N
1702	255491	Amar Mukhlis Mohamed Shawqi Ismail Ibrahim	255491@eru.edu.eg	$2b$12$QWbaaXGMje716Nx/BcPBhOll5NPplfske./5.wfnKmdXKi9XIwJMi	1	STU	general	t	\N
1703	255493	Mazen Alsayed  Ahmed Ahmed Alsayed	255493@eru.edu.eg	$2b$12$WDakTNFlq694Qc3gWQ9.nuBnZluEeYbSDiL/BHvv6xtPFqv3ZrxPq	1	STU	general	t	\N
1704	255495	Nada Hussien Salah Eldin Mahmoud Eid Slama	255495@eru.edu.eg	$2b$12$DSOO0Ms2YiVm.d/ftFtr0Or9HMkQ41hwQTubGFoOP5S.tbf3hfIR.	1	STU	general	t	\N
1705	255496	Amgad Fathy Abdelmotaal Elsayed Kasem	255496@eru.edu.eg	$2b$12$BgWmffPyA391Xmrilaqw6eAa85Uox3OCY1DLMFXcY19ldL9pY0H0e	1	STU	general	t	\N
1706	255497	Ahmed Samy Mohamed Mohamed Ali Elhalawany	255497@eru.edu.eg	$2b$12$Nl4PaDmYkJ1goqUDMLLFwezJWsafBxGVFPgE59XCoIp2zqHiXfuBy	1	STU	general	t	\N
1707	255500	Shaimaa Osama Ali Mohamed	255500@eru.edu.eg	$2b$12$9y/62RpdNGrr.hPW2PVVEuToU7sgDm1WufoqyxPjAQhEWrQ20bOVC	1	STU	general	t	\N
1708	255503	Ziad Hamdy Zohry Sayaah	255503@eru.edu.eg	$2b$12$jAGwa9UVdzrOQ0NAxuh0xOqgy49RKbOniZ1muKdpeU3P3V2j7nrZ6	1	STU	general	t	\N
1709	255508	Kenzy Yasser  Othman Hosseiny	255508@eru.edu.eg	$2b$12$dLsxqKuRPLdh9md3y0qpFOO9E/kxpmtrWC4QzoNnxzToG7PSQiUIG	1	STU	general	t	\N
1710	255509	Mai Ismail Mohamed Mohamed Mohamed Salim Halal	255509@eru.edu.eg	$2b$12$aqYcx4Sb69k4gEdV5tZrzO8EWZGuutoI0B.nnXAM676KN1zWzujci	1	STU	general	t	\N
1711	255511	Mohamed Ali Abdelfatah Atia	255511@eru.edu.eg	$2b$12$ybtkanaQK1ZOVc5rSOELEeAFtweMVqdF4alos4f3VO6gNi1VXr9ue	1	STU	general	t	\N
1712	255512	Mohamed Ahmed Mohamed Mohamed Abdelaty Auf	255512@eru.edu.eg	$2b$12$avosjpNsdrjvx7GXOfQnyuZzc0vHY1dQ2cae1g5Z1iuIbuuwAjx4u	1	STU	general	t	\N
1713	255513	Basel Hossam  El-din Sayed Mohammed Elgareb Elghobashy	255513@eru.edu.eg	$2b$12$zzSimwcr/s9MXYmfk/QK..xsJj/VPVdDD1XtwpUGVYronjKdjKG2e	1	STU	general	t	\N
1714	255515	Ahmed Mohamed Ramadan Ali Mohamed	255515@eru.edu.eg	$2b$12$fTMXQgaHqrnHCUWaUYfrde56ImHUpjQxmwYdCRg2AhOfBhWJymqUq	1	STU	general	t	\N
1715	255516	Omar Mohamed Abdelrahman Mohamed Elsayed	255516@eru.edu.eg	$2b$12$gHNXo9ZEI6iiTyxYSKhLu.mN0joFwvS1z1ULs5qWEEj.gFGPEOMPq	1	STU	general	t	\N
1716	255518	Tabark Khaled Mohamed Attia Mohamed	255518@eru.edu.eg	$2b$12$cpR7zhlsRGKMVbcBtNZ5EOLkhzv.4ywhNrKJvNNs1pmwtxWWMOyGy	1	STU	general	t	\N
1717	255522	Hassan Yasin Ahmed Khalil Ibrahim	255522@eru.edu.eg	$2b$12$tJFvpncFiozPOvPqEsT//OV3cxfprNOlZHECS/bTpkevfSf.Gl.ZW	1	STU	general	t	\N
1718	255524	Nada Bayoumy Mohamed Bayoumy Sayed Ahmed	255524@eru.edu.eg	$2b$12$nsEYZjhTeIZaS7zsMUWvz.Xn4KY9s9OfzMk3Ppd68pd4ftWfvkdUa	1	STU	general	t	\N
1719	255525	Sima Mamoun Soued	255525@eru.edu.eg	$2b$12$FLbNhM1BfWDWAG407eBtaek7S/JHV67S.MRWQZzS5FOQ.UBZb9kL.	1	STU	general	t	\N
1720	255526	Abdelkader Yasser Lababidi	255526@eru.edu.eg	$2b$12$Bh7a1.f5.HGNevHuX6PLW.QPd1g7dmXsZhelQJ/nXJ7l3oBus5Muq	1	STU	general	t	\N
1721	255527	Mohamed Alaa Aboelsoud Mohamed Khalifa	255527@eru.edu.eg	$2b$12$Zg1EXZ5NJBTEbtoyGakVOennf1KGSGSq1MeAWQNQGoLXCrjRXQRjW	1	STU	general	t	\N
1722	255528	Feryal Ibrahim Sabry Ibrahim	255528@eru.edu.eg	$2b$12$KOKeTpA2SfcS2rz1HDkdS.ztHPNit0ZAtyt4v8qvprbIZT4rqgetG	1	STU	general	t	\N
1723	255529	Abdalrahman Khaled Anwer Kholossy	255529@eru.edu.eg	$2b$12$XJJpZXL7S3wZMdNpAIvuYuyiVvlbhMYJ0Ckb..ayBxRBFQzyJke1G	1	STU	general	t	\N
1724	255531	Bassant Emad Hamdy Abdelkareem Abdelmaged	255531@eru.edu.eg	$2b$12$NfngSAS.xYxGsHtnzwWmpuixWJTzfN1mlz4IVz8LRjQavuwxb4fMW	1	STU	general	t	\N
1725	255534	Elsayed Mostafa Elsayed Zaki Mohamed	255534@eru.edu.eg	$2b$12$M0ikdPD1LG8TFg/nxlJQd.MLLrc2SYMwnx34kkNR6jHxo1SUivE2m	1	STU	general	t	\N
1726	255535	Mahmoud Salah Elsayed Salama Shab	255535@eru.edu.eg	$2b$12$fLw5JTQFP7Adu9JCBiZOveXEfTr7LxzUb6CdspMXfTFxBLJsoXCWy	1	STU	general	t	\N
1727	255537	Shimaa Ahmed Helmy Abdelstar	255537@eru.edu.eg	$2b$12$MMCpIjWG/9zgQr27CvdRxuELjwSc0.xrVwA7sTbNlbsDKjEM.PO2m	1	STU	general	t	\N
1728	255538	Mohab Osama Fathy Fahmy	255538@eru.edu.eg	$2b$12$xmb90vJ4pbkI.RXS2Y7Wh.z.wbl88GHk/mFZsomb2H.zebIqoHUim	1	STU	general	t	\N
1729	255539	Ahmed Alaa Mohamed Mousa Amer	255539@eru.edu.eg	$2b$12$cU9yJAy0Fy57kmKY4/20IOfd85GJdjHlFGJI0WAlkkNvkU4U2xMDe	1	STU	general	t	\N
1730	255541	Youssef Ebrahem Abohashim Aql Alsayed	255541@eru.edu.eg	$2b$12$V8n22SOjMzX2hr/ttXgtre3u7u7avQ4phjBIGTkA6sgcIhJZIMhzO	1	STU	general	t	\N
1731	255544	Kerollos Ashraf Isaac Naguib Tanious	255544@eru.edu.eg	$2b$12$hSUXI2b4rMf7ve635zYMbupuY4LD7DSYhQOQ0IRCq1oXuEz9Q3zGm	1	STU	general	t	\N
1732	255545	Abdulrahman Emad Mansour Salim Soliman	255545@eru.edu.eg	$2b$12$Hm5Ny9SZRf389sfiLhHJSOZQZ1QPxDnVyvzNvwwm9COa1BTNAi7Fm	1	STU	general	t	\N
1733	255547	Judy Emad Mohamed Osman Mohamed Elalfy	255547@eru.edu.eg	$2b$12$7wDzDNb3csV6JJuyYnh1m.KXcRsnLREMUugsBcSEMajtO/h.VDzdS	1	STU	general	t	\N
1734	255548	Menna Mamdouh Fekry Hamada	255548@eru.edu.eg	$2b$12$7rfTIluCICCB2/k2a1rzCOapXSPZ7naC/Df60/wKcn5j1nxjst9FW	1	STU	general	t	\N
1735	255549	Beshoy Bassem Samir Sadek	255549@eru.edu.eg	$2b$12$XEOUQF6eN3gJ4eyo/gkDYe4/n8BCNvR5euXnfJWQ5x0AEmtFiyoau	1	STU	general	t	\N
1736	255550	Mohamed Ahmed Ali Abdallsamei Alnamky	255550@eru.edu.eg	$2b$12$AH3K8kbvO/O/dAaemS0NSuvvBiyi9VjfuzjRCqc0tZUvvjYua8.3S	1	STU	general	t	\N
1737	255552	Mohamed Ahmed Mohamed Mostafa Kermany	255552@eru.edu.eg	$2b$12$qtdiJccKtl20CQoDcPtV7uIdbe3fc4sjll2DxwiuXtCg6v.kVnkBC	1	STU	general	t	\N
1738	255555	Lina Ayman Soliman Jaber Atallah	255555@eru.edu.eg	$2b$12$7bHOp09uuwg1uAd/K/8UFe1aOmlBv/ns6exPfdtI4jkkU/u7lCvea	1	STU	general	t	\N
1739	255561	Mariam Tamer Mohamed Elhady Mohamed Seif	255561@eru.edu.eg	$2b$12$tZBPoISOWJMy0SkCmgqMVOaN2Sq9srCdAMcvcIC6yU6seH2eNChgm	1	STU	general	t	\N
1740	255565	Mohamed Ahmed Mohamed Saleh Elsersy	255565@eru.edu.eg	$2b$12$kALpy0Ru.DyoR.mmDJPwFOgtNLx997dM4MW.2T54RKKBayVu.O8bu	1	STU	general	t	\N
1741	255568	Ahmed Elsayed Abdelhady Ahmed Mohamed	255568@eru.edu.eg	$2b$12$6j8G6DgD/F9KjRZwc6WKz.bJ/310kYtDHDmZnzw7RKKkuWbQfRo6m	1	STU	general	t	\N
1742	255569	Hala Tarek Abdelrahem Masoud	255569@eru.edu.eg	$2b$12$Nm5ydPe.0IAVgN3iZA/YQO8nSygnKM6QsfPNRIb4y0HqfQpLi8Hmi	1	STU	general	t	\N
1743	255570	Malak Mahmoud Samy Gomaa Elmadawy	255570@eru.edu.eg	$2b$12$C9CubPlrpCpQg4jXsMfafe5wTJzCAMtPOIWADky/s/oZ7oY4FA8J2	1	STU	general	t	\N
1744	255571	Mazen Mohammed Salah Mohammed Abdelwahab	255571@eru.edu.eg	$2b$12$vuFVMUqgCo96TWcX9fHGzexOLIayH3oBFe0Up3cNrRoOjoF3FM8WW	1	STU	general	t	\N
1745	255573	Maryam Mohsen Fawzy Osman Desoky	255573@eru.edu.eg	$2b$12$aDKE8qhQaLDFqpV7yiQP9eeV1IS6PCfAUOEFjSV7jZtT0Cd4xOtD6	1	STU	general	t	\N
1746	255576	Radwa Medhat Abdelmonem Omar Zedan	255576@eru.edu.eg	$2b$12$eM.N8ikycL0qfjtdH8y9FOeJ8oVg2yJvvf2BwBzRZIq/18rIQmS7O	1	STU	general	t	\N
1747	255577	Ibrahim Alaa Ibrahim Hassan Ibrahim	255577@eru.edu.eg	$2b$12$cf.BkoRsr7eK0BOsZAOEpeSuQXdiEB9wEo8/WhJ2MpFzOcqjTpr.W	1	STU	general	t	\N
1748	255579	Peter Khaled Abdelmasih Elias	255579@eru.edu.eg	$2b$12$6q7AeX0i8iraDwxUldmNSeZ04tfplcBDkuk9XiVHq1whgXaXENKFa	1	STU	general	t	\N
1749	255581	Abdallah Mohamed Haridy Hasaneen Hassan	255581@eru.edu.eg	$2b$12$J/Ebj3odnLiB6P9xxPpsSOh49C0OVpFjhnKwQ47u3oC.Xy/SEeOH.	1	STU	general	t	\N
1750	255582	Haidy Abdallah Ahmed Elsayed Bassiouni	255582@eru.edu.eg	$2b$12$JEGgKukaIOT/jzL/IfsKPeOUiT4BkCrj8tRKU6IM8CdMMGPVyERSW	1	STU	general	t	\N
1751	255583	Marwan Ahmed Sayed Ahmed Dwiny	255583@eru.edu.eg	$2b$12$gTKjHZnpxYDH6r7P8UXh4uaxfAbC8YbFC7KABHMIcWPB7tpN6Regi	1	STU	general	t	\N
1752	255584	Rokia Hassan Mohamed Mohamed Hassan	255584@eru.edu.eg	$2b$12$i5aT31lvFY5Or7aArYey.uK9cvMxS4EJyYpprpZM8gq22h3hZ8e/2	1	STU	general	t	\N
1753	255585	Abdelrahman Emad Hamdy Abdelmonem Wahba	255585@eru.edu.eg	$2b$12$nCkkZjQjzTvG697mpsa4s.64K3VUFFe81P9FDzLMfx6W2F.SXeGmG	1	STU	general	t	\N
1754	255586	Mario Makram Makin Reyad	255586@eru.edu.eg	$2b$12$3pQjoiA6MppW8BsFmD.S5uB0w5hHw3GO9xduiior/ITQOF58rCF4a	1	STU	general	t	\N
1755	255587	Haneen Murad Abdulhamid Abdulkader	255587@eru.edu.eg	$2b$12$r8zGqM5Yga9h6n1SSUzj0udtKOe/V4Mg51IOwYyPy.jyXKVDHgE8u	1	STU	general	t	\N
1756	255588	Sama Mohammed Samy Saad Zagloul Elsayed	255588@eru.edu.eg	$2b$12$bKHHfKjjHpo5PMFid70Tbeli7ks2xiclxtVFK/Du2FKdFgL0Ca3zK	1	STU	general	t	\N
1757	255590	Saga Moner Elsayed Mahmoud	255590@eru.edu.eg	$2b$12$VcfCNZiotf0YIjDEqRM4a.Mcm..KiOMlwlZcKl9.18szLOnKACkZ2	1	STU	general	t	\N
1758	255591	Kareem Mohamed Elaraby Abdelghafar Ismail	255591@eru.edu.eg	$2b$12$BMLBhlzx8QCfISYHJRxWpOCkz3zQM5B4PyvGdGbeQHnfRvUeiKrvu	1	STU	general	t	\N
1759	255593	Malak Mohamed Saad Meawed Mohamed	255593@eru.edu.eg	$2b$12$P8F0Ne4HiZKZrgNPlRiMF.D2hbmMHRcUZefR3zuzwgBTYeXGOUGJS	1	STU	general	t	\N
1760	255595	Mohamed Mostafa Galal Ahmed Essa	255595@eru.edu.eg	$2b$12$WwkujBlDk9ibyQO.VWSW9e1XciCQ0HcubUkAC4bvXiFTO/ZNt9ejm	1	STU	general	t	\N
1761	255596	Ahmed Elsayed Ahmed Mohamed Elsherbiny	255596@eru.edu.eg	$2b$12$YxlVCBFC5F86nPMY77UwG.q6cNY4GvFgNwL8ZJ3HQLvuWBuvmd7xC	1	STU	general	t	\N
1762	255597	Omar Mostafa Mohamed Ahmed Elkordy	255597@eru.edu.eg	$2b$12$6X/G0QXTj.fVQLBXhlxXS.fmFqn5.5hqyajx8GbTafAweWwVzx8jK	1	STU	general	t	\N
1763	255598	Verina Halem Lotfy Halim	255598@eru.edu.eg	$2b$12$eTa4ZYId503zTzWe76/3sOpl22Tocx0Dt.1fxyKj/4Vk78snKM7Ge	1	STU	general	t	\N
1764	255602	Mostafa Mosad Mostafa Abdelzaher Eleryan	255602@eru.edu.eg	$2b$12$SNRfg2NG5ly7m9sqzx4TvOi8uZX3GuUlXdy4xvfZUDT69Xprl1N5m	1	STU	general	t	\N
1765	255603	Ziad Bashir Abdelmaboud Mohamed Abderabo Zeid	255603@eru.edu.eg	$2b$12$HhvbDiqx7yl6H4BNKfFwT.BNp90qdZAo5i1/02ZSlOgyBHP7zZj6.	1	STU	general	t	\N
1766	255604	Mahmoud Wael Mahmoud Abdelfattah Elbana	255604@eru.edu.eg	$2b$12$B7cu4syZfVQvxSK8IeQma.dnh8hOGoxsE00.qdQBgguxjHW2Y1Tue	1	STU	general	t	\N
1767	255606	Malak Bahaa Abdelhade Kamel	255606@eru.edu.eg	$2b$12$7EjhaISMyFI33gnKGR3cWufrG/83wVrE5gzfKTBQEatiVSNV6x4G6	1	STU	general	t	\N
1768	255607	Mohamed Ahmed Fadl Abdelfattah Mahdy	255607@eru.edu.eg	$2b$12$H4N8eWBvNKRqlaEBs2CjM.0KxCAjoBasfX7Gclo8iqZeJyNN.LIOe	1	STU	general	t	\N
1769	255611	Youssef Mohamed Abdelraouf Elrefai	255611@eru.edu.eg	$2b$12$TVhIVgc.3kYR0YvH65UzRu3ERFimoqxWKGlQrEcEgVLcD4O4FTTAm	1	STU	general	t	\N
1770	255613	Arafat Said Abdelmonem Saleh Mohamed	255613@eru.edu.eg	$2b$12$E6d0zfrDvR8ZIwvJ5ZKaI.tOJ2sTzLQyfT614OnPwr7.u//h5anRi	1	STU	general	t	\N
1771	255614	Ahmed Ashraf Ahmed Mohamed Ahmed	255614@eru.edu.eg	$2b$12$mSTPxs.kB5Gv14fMy99ZieOZakC4iDAj/uLz3NaLxRpht6utXYXVq	1	STU	general	t	\N
1772	255615	Rell Nasir Yousif Mohamed	255615@eru.edu.eg	$2b$12$bm8ds5pMxkgY/V3wGQ6HkuP59e57eTQGYZpBssieFeGAz.m.P7/DC	1	STU	general	t	\N
1773	255617	Ahmed Badran Mohamed Elsheikh Issa	255617@eru.edu.eg	$2b$12$iLgp0eOZzYIxy2b8DihUOuUIPHlhht8.UQ79oyCaNtGY4DRqoA1mK	1	STU	general	t	\N
1774	255618	Yousef Ahmed Shokry Hashem Mawhub	255618@eru.edu.eg	$2b$12$4UzKyDPX7eQAVeMR12TVje6c1VEer.zNmvONdWca7Jn565RRQ8WM2	1	STU	general	t	\N
1775	255619	Retaj Adel Attia Mohmed Mahmoud	255619@eru.edu.eg	$2b$12$SeFUIHqxfJgkfaCZ0rJCIOemFBGTy6q42EwukDvl0nisk05CQcLFq	1	STU	general	t	\N
1776	255620	Amal Yasser Sayed Ahmed Badr	255620@eru.edu.eg	$2b$12$c.E5XRW733f5tj02ruCbH.Wepve2MSb2wAPvKlncpIVrdn8BmuQxi	1	STU	general	t	\N
1777	255621	Hassan Mohamed Hassan Salim Elsaid	255621@eru.edu.eg	$2b$12$IhqA3T9fT7B7/5KZCTR1Xu4.BCy5znAnnRdvkHYNUa8Gy0Wil2pGS	1	STU	general	t	\N
1778	255623	Ahmed Ashraf Abdelhamid Ibrahem Mohamed	255623@eru.edu.eg	$2b$12$ThcZjqnA3vgjuI56g71UyO4c5Nlng39CZfmgbfFm7cJFL18hMnZUW	1	STU	general	t	\N
1779	255624	Mohamed Salah AbdelAzez Abdelhamid Abdelgany	255624@eru.edu.eg	$2b$12$JscSdWK.HJcLXz20ukZx7uiKgvqgJKf9hqHwC/TGksXFyQwJxGOLS	1	STU	general	t	\N
1780	255625	Jihad Mahmoud Abdalrhim Ahmed Mohamed	255625@eru.edu.eg	$2b$12$E.RIrDbd7k7kw1j6gCWlueSVJqR6453ESsQV2GdqmuF8tWHtOKNwq	1	STU	general	t	\N
1781	255630	Hana Moustafa Shabaan Mohamed Moustafa	255630@eru.edu.eg	$2b$12$Um0Ch9E30If74SztjZi3kef2BN4AfMFjqixvwsb15F3ViF2rQY.Xq	1	STU	general	t	\N
1782	255632	Jana Mahmoud Ibrahim Awad Hassan	255632@eru.edu.eg	$2b$12$8rb8jJJHJgHdDku9zyBL/eRgmyOycN8uWiU7mSFW66h8VTl//M/6a	1	STU	general	t	\N
1783	255633	Aisha Mahmoud Salah Abdelnabi Mohamed	255633@eru.edu.eg	$2b$12$mpaTbO4NPjRGOT4GX3YWVuDEijC5b9sBeB7noy5k2LnDvOU37Lmna	1	STU	general	t	\N
1784	255635	Mahmoud Gamal Mohamed Ismail Ahmed	255635@eru.edu.eg	$2b$12$8bZk13zzcDp8NBVGHMXCfeL9fKS5WEzKASNaChtRI0IuL4Wnt9382	1	STU	general	t	\N
1785	255637	Karim Mohamed Tolba Shahin Sakr	255637@eru.edu.eg	$2b$12$eQbdv9Hc/xEkkR6JFQqrPukDhsZkCaSb0FXFyYmHrfbfwgdgTCFsm	1	STU	general	t	\N
1786	255640	mahmoud Kamal Basioony Ahmed	255640@eru.edu.eg	$2b$12$Ipu.iZGNuSZrbmSIsOQzt.Jur9d8t9H9egEQXTFFK0vgAZqQzr/te	1	STU	general	t	\N
1787	255641	Nada Mohamed Fathy Mohamed Abdelfattah	255641@eru.edu.eg	$2b$12$UpqVHWrW/GwyGFQLukS/x.DqHA5a7nx88R1wvRVJGPRluBCFzbCoO	1	STU	general	t	\N
1788	255642	Manar Hosny Ibrahim Mahmoud Mohamed	255642@eru.edu.eg	$2b$12$RIa8AoXWI5Sp0Ki3K5VnUuwW1IXT5bhoUXCocwsZO3hGJBACHru.i	1	STU	general	t	\N
1789	255643	Mennatallah Ahmed Said Zaki Mahgoub	255643@eru.edu.eg	$2b$12$D8CIGmfSLf7fUjlZNq74Q.plf3MZHKgWwHoj5D5xNBVizrXJJPUcK	1	STU	general	t	\N
1790	255644	Aya Reda Ibrahim Mohamed Hassanien	255644@eru.edu.eg	$2b$12$NJoq5I8xZwxCcrTUWq1JNeoZmc1ap4IMH3pvCCgxEQSvIoBVgdMba	1	STU	general	t	\N
1791	255646	Mohamed Khaled Mohamed Hefnawy Hefnawy	255646@eru.edu.eg	$2b$12$2dZ/5I8TbE/GFoVbWbSwnO5TpjzcWXBFy.W38/2RmXLAi6YwqUu7a	1	STU	general	t	\N
1792	255650	Khaled Murad Mansour Abdulhameed	255650@eru.edu.eg	$2b$12$X1J3GGWOM5YihVgLn/Wtq.cRbnuJZciZz.lxHL5FQSlTTcO1VxkTC	1	STU	general	t	\N
1793	255651	Abdelrahman Salem Ramadan Aldwaib	255651@eru.edu.eg	$2b$12$.x9i8VyDnxWHYsEdoVfMTOMJZ9w8Z7b00DE6nlhEtK9k9v0iSO1AS	1	STU	general	t	\N
1794	255654	Sara Hassan Younes Ali Hassan	255654@eru.edu.eg	$2b$12$oH682Duygd2H4VNfFowTreD/CmSohjfUQj40tbmiosQVI4k4a1.gi	1	STU	general	t	\N
1795	255655	Salma Hamdy Mabed Farghali	255655@eru.edu.eg	$2b$12$RrKhmQABJOkLmDvFisSJweIJ2L4cKVinj/Ol.irxutqSbZdL385ei	1	STU	general	t	\N
1796	255656	Mahmoud Ashraf Abdellatef Farag Yousef Elkordy	255656@eru.edu.eg	$2b$12$DN8NlP4Jv2hCFjBOx5m7S.ECT9JPqI3gHh/U6LjSgcGJVCxfri0U.	1	STU	general	t	\N
1798	255664	Mohamed Ibrahim Mohamed Ibrahim Abdelfatah Kalmoush	255664@eru.edu.eg	$2b$12$X0ASlPh.4PI8ZBMQeD.qB.O3a4fz6HlFt3lBWgYHDj2wUSviq.etS	1	STU	general	t	\N
1799	255665	Rawda Ashraf Abdalmoez Gouda	255665@eru.edu.eg	$2b$12$lm8emHpCxDosMdGwIK1bsO0Cz4b3ngsp68dEr6X5u0JeUs3nHSxAy	1	STU	general	t	\N
1800	255667	Omar Morsy Ghanem Morsy Mahmoud	255667@eru.edu.eg	$2b$12$5liYDw5Z9hhIFY/qySon3e1I61Q1YhV3fBKk45.ANhWb3RkeZKDQe	1	STU	general	t	\N
1801	255668	Mariam Ahmed Hamal	255668@eru.edu.eg	$2b$12$hwPG98mtH.bPIfgaIkTLXeeSAhmqR03wSMJYMUtqwuDuF60D/SuQi	1	STU	general	t	\N
1802	235448	Yassin Ahmed Safwat Hefni	235448@eru.edu.eg	$2b$12$DENDqvnduK3eSAT9IFV62O3Yd00rfh09u8eDkfY1QrzpeRlUYvFgi	1	STU	general	t	\N
1803	235460	Samuel Wahba Girgis Mekaeel Girgis	235460@eru.edu.eg	$2b$12$tSwHXoCbexnTlO3B5u0ks.B/Vo4b6HcI.v9OYFEjBKwoqLRq7HP7.	1	STU	general	t	\N
1804	afd8ce4f	Elsadek Hussien	elsadek-hussien@eru.edu.eg	$2b$12$wNIV88SdbN8mUtAddmPxMuuvk59QMmZWl.QVcPp4mUYoTL5H9DFiS	100	DR	\N	t	2026-06-09 23:02:55.541112+03
1805	255661	Haneen Ahmed Abdeslam Mohamed Mansour	255661@eru.edu.eg	$2b$12$r37N97eni02ZW.MxhXqd1OLp2jMaxS5cHD1FutbTi.6T/.SBVnyt2	1	STU	general	t	\N
1806	205005	Mohamed Khaled Mohamed Khaled Elleithy	205005@eru.edu.eg	$2b$12$QlXZOWD6ZiaoFuVHKe9FrOix9z4zl3oZ1Vqsy/thaOkTggVa/B0cO	3	STU	data science	t	\N
1807	205009	Hady Ihab Mohamed Ayman Bandary	205009@eru.edu.eg	$2b$12$jsNhtzS9avW5B6b6v1r79ud7PlYzEg9uY6ox5006jbCob.oTosaGG	3	STU	data science	t	\N
1808	215101	Youssef Mahmoud Youssef Rizk Basyouny	215101@eru.edu.eg	$2b$12$EfAn5fkn9PBnopMAZwavnu7b5Waxq7ySBLc2xmqshfl.ZPHA5wq2q	3	STU	data science	t	\N
1809	215133	Mina Bahaa Shraby Eskandrous	215133@eru.edu.eg	$2b$12$A4HN3eab3jErGF3ULVn/E.aaa0LxWglFCTzW2IAMdbSX24YiAF/.i	3	STU	data science	t	\N
1810	235010	Ahmed Khaled Ali Mohamed Swefy	235010@eru.edu.eg	$2b$12$AsKwJEsBdGB.xmIUo.29Y.6EyGMHydptzQQAZR6tguWPM.ZubFdaq	3	STU	data science	t	\N
1811	235018	Ahmed Walid Ahmed Abdelaziz	235018@eru.edu.eg	$2b$12$tr94xSYAjOHXIFDrKeZl9eY1zBXXS4gYXlMSzqZIm6F0GCTBOaOdC	3	STU	data science	t	\N
1812	235059	Hana Mohamed Ahmed Abdelfatah	235059@eru.edu.eg	$2b$12$WHi2BxxPpTwAcYBiFeLHTeuOdoQqnfansqReKSGk3ytX.1IYNWLjO	3	STU	data science	t	\N
1813	235066	Ahmed Saber Abdelmonem Mohamed Ibrahim	235066@eru.edu.eg	$2b$12$j4ebREC7pNB6Az.F255uFOPRBkl3JHTAIO7IUhtp4nB.Y9V57hNw6	3	STU	data science	t	\N
1814	235068	Reem Lowy Elsawy Abdelfatah Elsawy	235068@eru.edu.eg	$2b$12$E640dYdj09rxPcACgHrcj.mzeUTsDxrdHXf/FZI4XbgAyxV5EP34a	3	STU	data science	t	\N
1815	235097	Rawda Ahmed Khairy Ahmed	235097@eru.edu.eg	$2b$12$YP3.p04pibeshBiNgImB0uIBbTASqSctUC4ldmkH7iDdgrKp3wxYK	3	STU	data science	t	\N
1816	235099	Yomna Mohamed Taha Helal	235099@eru.edu.eg	$2b$12$t.QBedMD.ABZxRO6iBZFKeWBr2GoxSwbMdBlT2zMRQLBTxIcYCBAe	3	STU	data science	t	\N
1817	235143	Nour Eldin Mahmoud Shahata Mohamed	235143@eru.edu.eg	$2b$12$jxe8B84dmd..FD/a9y6Vk.Yj1bVZmA9ydt6FoTZChnJ2Zi1biJaee	3	STU	data science	t	\N
1818	235184	Menet Allah Hossam Abdelbasit Elshaer	235184@eru.edu.eg	$2b$12$CjnBwMivooAxlQ1/h.KZUOBj18se3VwAvYzm1zTX7Bc4Imm7WVkKa	3	STU	data science	t	\N
1819	235185	Haneen Hossam Mohamed Elsadek Mohamed	235185@eru.edu.eg	$2b$12$.qtFnAxo13g5o0RDJVq9GeSPUm9txxMjYIkxsQej0HvqW.UqjyzkK	3	STU	data science	t	\N
1820	235227	Mariam Abouzeid Abdelhamid Abouzeid	235227@eru.edu.eg	$2b$12$Tr8GKWqnYtkk1dIKoaSoNetQuCry0YmvJOcnGe/VfCI9ztAD.6b0W	3	STU	data science	t	\N
1821	235229	Menet Allah Mohamed Elsayed Abdelhamid Saleh	235229@eru.edu.eg	$2b$12$eEsFSCduZE1hIg7bt/TX7.YIK0oqfP2bkKAlBOUayuTDNUcIntJLu	3	STU	data science	t	\N
1822	235248	Ahmed Abdelnaby Ahmed Abdelfatah	235248@eru.edu.eg	$2b$12$xpCisewbdeykGOtkv2qLze3mlzsxOBznpRf7K3b/u3ocACgj.Pqji	3	STU	data science	t	\N
1823	235272	Rowan Hany Salem Gouda Elsharkawy	235272@eru.edu.eg	$2b$12$FidHmTsn0TX6jlqH4/3.9OgydnONCr6QOFiX/YAezfooOv0tmpAVO	3	STU	data science	t	\N
1824	235280	Basmala Mohamed Mahmoud Abdelaziz	235280@eru.edu.eg	$2b$12$4RjxrNKLXtWUEKgraSv3V.WEV9inLjVy/b3xYg/zY2cozWhoJEFkq	3	STU	data science	t	\N
1825	235283	Maya Akram Samir Labib	235283@eru.edu.eg	$2b$12$7r3HYuy9cawbQAl6rOy1zuGAdfy.A/MO52TWilb46SzDW/r7VE5ry	3	STU	data science	t	\N
1826	235287	Malak Emad Hamdy Abdelaziz	235287@eru.edu.eg	$2b$12$twVDR7ZFomNeRZ4Kf/kIJ.OO2Mca4tpugafZBax7Lzw8p9Hqv.wfW	3	STU	data science	t	\N
1827	235288	Moaz Gaber Abulhamad Ahmed	235288@eru.edu.eg	$2b$12$qk9lfOn6FnHSTqIbZ2377.W0GL/fqQ5rplpiqMzedWRgmtEqr8Kqu	3	STU	data science	t	\N
1828	235291	Judy Yasser Ahmed Abdelmohsen Abdelmonem	235291@eru.edu.eg	$2b$12$WffckKO180ihOShdUAAaDecUIetG.s.aD35yTUdZorG8SgM.fhhim	3	STU	data science	t	\N
1829	235324	Rana Fayez Mahrous Atia	235324@eru.edu.eg	$2b$12$loFsxJuvztqxEsbGlO3nYOCmMOj4hKexPoWUk8SaVZl..zehaiFrC	3	STU	data science	t	\N
1830	235379	Hossam Ahmed Mohamed Younes	235379@eru.edu.eg	$2b$12$aw8W9VqMMxZv6Pij3os9neqqmJnaWwH6N1tjidKSPuZ9upawxWbcW	3	STU	data science	t	\N
1831	235382	Youssef Osama Shahata Batahish	235382@eru.edu.eg	$2b$12$UUzXbAe5sSC5E4UIdDYj7ucfyENwzVERba33Qj721pKT1S/Z4scFe	3	STU	data science	t	\N
1832	235383	Salma Ashraf Gouda Mohamed Hassan Elmakhraaty	235383@eru.edu.eg	$2b$12$mYCcrEjbF3vBfozFAC4FZ.V6EmblhcE8fxy1tAIz9z0dzhjiwp1D.	3	STU	data science	t	\N
1833	235391	Abram Michel Mahmoud Abulsaad	235391@eru.edu.eg	$2b$12$H6yh.wlDT3ZUu65mAvYpp.3Xe8fimgg565krAxiHlAf4iMJJF3H4i	3	STU	data science	t	\N
1834	235431	Hamsa Hossam Ahmed Abulayla Rokha	235431@eru.edu.eg	$2b$12$lvpkL7Tz8FdhyrDuUMQeKOCp8vqUgQm7JZ2bXFAaVFCL6gLR3lWn.	3	STU	data science	t	\N
1835	235472	Shorouk Abdullah Abdelmonem Mohamed Mohamed	235472@eru.edu.eg	$2b$12$ZVwZzRS4ignlITT8GsCLKeCniYLqLQcn6TiNzEzMCaoPK2VXtBqdm	3	STU	data science	t	\N
1836	245073	Farah Ahmed Elsayed Ahmed Ismail	245073@eru.edu.eg	$2b$12$mKnTZT66ya8CIAwEgEWf2eqJI6M6STyL/3nt7ele0iX2ISc3Txr4q	3	STU	data science	t	\N
1837	205037	Marwan Mahmoud Mansour Mohamed Abdelhalim	205037@eru.edu.eg	$2b$12$Ofz/qUnmRoAT6.QYcuGRpe3PZ1375wuFuFJv7.lPGi04xAdXczj02	3	STU	Artificial intelligence	t	\N
1838	225062	Ziad Walid Mohamed Abdeldaiem Ahmed	225062@eru.edu.eg	$2b$12$7z8cw3FXGx.rt7IscPMwROxrYmJuQXKLQxObkuxFKV3DMCkN5SLb2	3	STU	Artificial intelligence	t	\N
1839	225114	Marwan Mohamed Eldidamony Abdullah Mohamed	225114@eru.edu.eg	$2b$12$h.ettZW7zCvcTlsk3JYapOARnuGsoJeL95nzf.logo46b9n9mXHC.	3	STU	Artificial intelligence	t	\N
1840	225117	Malak Tamer Mohamed Elsayed	225117@eru.edu.eg	$2b$12$LxNg4eLRErl7MQXipJbRnODNZD/l5gwytr88hOJ6qUfn1dnEh7Jqu	3	STU	Artificial intelligence	t	\N
1841	225177	Ahmed Abdelnaser Mohamed Mohamed Mahmoud	225177@eru.edu.eg	$2b$12$gaVRu3fywGryHfYxbz80uO0Jpfl9fIczXKpGZsis7u9qCbX.4YQB2	3	STU	Artificial intelligence	t	\N
1842	225189	Abdelrahman Omar Fawzy Mahmoud Ibrahim	225189@eru.edu.eg	$2b$12$t33P.PdahrhPNYsJsrUfR.DZ7XlDQ6.OZzN3dDr6XZGfwuEu0klRy	3	STU	Artificial intelligence	t	\N
1843	225205	Seddik Wael Seddik Mahmoud	225205@eru.edu.eg	$2b$12$tDMVeUF5oL0dQREX6RDUiOhyQN2W7Cg7FH4kJwhQkHzqPMp6Bq6x6	3	STU	Artificial intelligence	t	\N
1844	225231	Ahmed Ibrahim Mamdouh Ahmed Munir Darwish	225231@eru.edu.eg	$2b$12$4UVMm2xDk73iuLlNSqiabeqHu8qyFb6A8N0NJTdb0v0QK0hVoPmRq	3	STU	Artificial intelligence	t	\N
1845	225261	Ahmed Mohamed Mohamed Soliman Atia	225261@eru.edu.eg	$2b$12$/DDH3x4tG0k1.fq586k2NuXcjNbls1WoVYpKWi3LXe9aAtWmqW/FS	3	STU	Artificial intelligence	t	\N
1846	225283	Ahmed Maged Ali Shokry Youssef Ibrahim	225283@eru.edu.eg	$2b$12$ZWLbRaom9tJCm3GUjrrJvu3SVKGDfZZHwwJjXV4e2f0U9y1tpI7.i	3	STU	Artificial intelligence	t	\N
1847	235001	Abdelrazek Mohamed Abdelrazek Issa Shata	235001@eru.edu.eg	$2b$12$7SwjWIgdvxuMlEV1Qk/v3eCrYTVawKAj4EwI19CK/1ktCJmf5w1vK	3	STU	Artificial intelligence	t	\N
1848	235003	Andrew Adel Tawfik Saeed Hanna	235003@eru.edu.eg	$2b$12$/qH6tdukCVOvcSE7CgdjeenkhIYoODUEAlTzd4SYf37s9H7yeCOvi	3	STU	Artificial intelligence	t	\N
1849	235004	Ahmed Ramy Lotfy Ahmed	235004@eru.edu.eg	$2b$12$chk5io6B6OK.vXYJVQ3lrO59EJuYPtciEqJdRcjkrbPBUIxXQy6Yu	3	STU	Artificial intelligence	t	\N
1850	235008	Islam Mohamed Abdelmaksoud Mohamed	235008@eru.edu.eg	$2b$12$Qu2nk58/Rq./3fBhFiKKTeZzqIXeFeI1zM6rcwndqG9PjyP2xmyca	3	STU	Artificial intelligence	t	\N
1851	235013	Youssef Ayman Mohamed Ahmed Elsayed	235013@eru.edu.eg	$2b$12$8cLYecC.aZjZUmwAfYKUGuUlMnIlrfQQJLYRxfWl5hG1LafsPC4oq	3	STU	Artificial intelligence	t	\N
1852	235014	Alhassan Adel Talaat Ali Ali	235014@eru.edu.eg	$2b$12$l9jN/3pN9jRqLsUIeI8p9.GGNid4oUZ2UodhVhhrV24tx5NTbV.zm	3	STU	Artificial intelligence	t	\N
1853	235016	Ahmed Mahmoud Kamel Mahmoud Khairy Hassan	235016@eru.edu.eg	$2b$12$A/octKpvd2/MN9/BsPX2CO1CtaXi2zPMydL4xixQjuz332Z84UCx.	3	STU	Artificial intelligence	t	\N
1854	235019	Basmala Hamdy Elgharib Abdelaziz Abdellatif	235019@eru.edu.eg	$2b$12$iM4jBM9I.mDCAyGe9dE0eOKNsX3kB.RjuTUg7xnvlWevp/y4HtiUK	3	STU	Artificial intelligence	t	\N
1855	235021	Samaa Ayman Abdelaziz Amer Metwaly	235021@eru.edu.eg	$2b$12$90UAnsuR04ci9WjZ8b2eGurZbTcHpOuWY4HhUPwywmMvUvJEiFeuK	3	STU	Artificial intelligence	t	\N
1856	235023	Youssef Mohamed Lotfy Mohamed Hassan	235023@eru.edu.eg	$2b$12$a8Ugx2fl1Z3IP8yMGUX6QusU8EAN/PruyOjxLhAuZavFIefTLmEKS	3	STU	Artificial intelligence	t	\N
1857	235024	Heba Talal Mansour Ahmed Ismail	235024@eru.edu.eg	$2b$12$UjTp1oTOYEe9Jg.NV/oxq.fLbQ3GUTq6VaCkJfgzsyalSiBTyDDce	3	STU	Artificial intelligence	t	\N
1858	235026	Ali Ahmed Mohamed Abdullah	235026@eru.edu.eg	$2b$12$YrQPJKJtbfb0VfF78UG3/uR9RfxR8doUNZ3oB5Xh.a6vd6RTWL3C2	3	STU	Artificial intelligence	t	\N
1859	235027	Omar Hisham Mohamed Mahmoud Khalil	235027@eru.edu.eg	$2b$12$Go3xgIQye23A4BAHl8AvqOTVPr8Z4WwpQXedo8XhRSmtH8GDiLd7q	3	STU	Artificial intelligence	t	\N
1860	235028	Mohamed Elsayed Shaaban Salama	235028@eru.edu.eg	$2b$12$st3TRVXKZH.V06YaM9fg6eJdRJECS7Ye99O/x.MPQRfttSK8rRMSe	3	STU	Artificial intelligence	t	\N
1861	235029	Adam Maher Mohamed Saleh Bayan	235029@eru.edu.eg	$2b$12$92BiudaCoQxHUUW/3juQXuUo5fdHxJCcShuokEwy4uIHtBRD5hgU6	3	STU	Artificial intelligence	t	\N
1862	235033	Abeer Elhegery Elhosseiny Moussa Elhegery	235033@eru.edu.eg	$2b$12$Dk8eWJf79pdHpWGX8uptnuVx6ryVk6Re0aA8VpOqlRIZPG3p8clnG	3	STU	Artificial intelligence	t	\N
1863	235036	Nourhan Mohamed Ahmed Abdelaziz Abdullah	235036@eru.edu.eg	$2b$12$0Uv4Vx8HVrHAW24bovYW5uZGbR2As4vcNL6qXX9NfhE6wrsT1wObW	3	STU	Artificial intelligence	t	\N
1864	235039	Omar Kamal Mohamed Gaber Elshannawy	235039@eru.edu.eg	$2b$12$VxvrgK.mfJ0Nid4zdaWfue0aKV3Qbv.nZm5r8f6S.aiy4dM7PGBRm	3	STU	Artificial intelligence	t	\N
1865	235041	Mariam Ali Mohamed Elsayed	235041@eru.edu.eg	$2b$12$KxgjWkv5Io.xHPbtf8M1LukjX2jjv1IXOiL/7RqjVUvKz3zPzfYMa	3	STU	Artificial intelligence	t	\N
1866	235045	Shahd Hisham Saeed Mohamed Qasem	235045@eru.edu.eg	$2b$12$B3PtR5nznr5GfAXTr9WnsuB2fR7EzGllnwOz0WQVB.ahLqn4p.4qu	3	STU	Artificial intelligence	t	\N
1867	235046	Lina Hossam Eldin Mostafa Ahmed Mostafa	235046@eru.edu.eg	$2b$12$lXB.9aPlTHRNSWad6vYkC.KZVCm/Td4nXk7DEp7Y9fiH4emGZBFWG	3	STU	Artificial intelligence	t	\N
1868	235048	Ahmed Amir Ibrahim Mohamed Khalifa	235048@eru.edu.eg	$2b$12$1wbnmnR4sYcv6ebHRl02g.QenwFwglYVj8hQJFWn8rLexQezFjHWO	3	STU	Artificial intelligence	t	\N
1869	235050	Salma Mohamed Sayed Hassan Mohamed	235050@eru.edu.eg	$2b$12$ivRu9MbMmCqfS07BW8xgc.JOWbAk6tPYN8udTgDmM3fYTdlB3fdeC	3	STU	Artificial intelligence	t	\N
1870	235053	Aseel Ahmed Hassan Mohamed Shadid	235053@eru.edu.eg	$2b$12$8RCtOJDYHIZTdPcTyV2eguo1yb3rcOcQOR2bbYQM8jAMcOgKl.C0.	3	STU	Artificial intelligence	t	\N
1871	235054	Menna Nageh Badir Mohamed Elsayed	235054@eru.edu.eg	$2b$12$7oIz.5IEaMfN5NKRogTQq.2LlBeBHTtNatKtqOEs4fxUclbJvgLeK	3	STU	Artificial intelligence	t	\N
1872	235056	Mostafa Ayman Abdelghaffar Ali Ragab	235056@eru.edu.eg	$2b$12$J8NA0KGO.KYwfOIE0/2hy.MyRsbqhiulArN6rVfsWciHAuW0NqjsK	3	STU	Artificial intelligence	t	\N
1873	235058	Mohanad Omar Mohamed Ali Dasoky	235058@eru.edu.eg	$2b$12$cvAFsht8LJHzP/FzcweEWOg3bPJXtxFTvySfyasEiZlCzBqoXDA8i	3	STU	Artificial intelligence	t	\N
1874	235060	Mohamed Mohamed Zaher Mohamed Zaher	235060@eru.edu.eg	$2b$12$F5O/Qow6p9SZxx0u95ZLSumzJIJoy.gMw7wZLQh41DKwUJyTrVbBy	3	STU	Artificial intelligence	t	\N
1875	235061	Renad Wael Taha Abdelaaal Ali Sabah	235061@eru.edu.eg	$2b$12$T7ZPFbn3Yjfz1EYcAa.xp./P9p8dWgIaKM6tJFzUMPVG2a5bhPgli	3	STU	Artificial intelligence	t	\N
1876	235069	Sondos Nasser Elsayed Mohamed Hamida	235069@eru.edu.eg	$2b$12$0l8.Op3W1heYGt4GTS1e7u0HehUAVjmJNzYD9iTdanJRfUm3a46uW	3	STU	Artificial intelligence	t	\N
1877	235070	Karim Mohamed Adel Mohamed Abdelmonem Hamza	235070@eru.edu.eg	$2b$12$Zgcyn7rI8Q5j7gyURanNlu7eOQLBrr2xBay2BmoiDcePYGaYm3BnO	3	STU	Artificial intelligence	t	\N
1878	235075	Weam Ayman Nassef Ismail Shady	235075@eru.edu.eg	$2b$12$Sx/tAEZEvAbFScm/prPOou5oXMVn.UO7h9fk.2WOvM1dyhEHsqmPO	3	STU	Artificial intelligence	t	\N
1879	235079	Malak Tarek Ghazy Mohamed Ghazy	235079@eru.edu.eg	$2b$12$THFfdZFub7NZcyIhZkUwJOxiXY5LtD3i/mPZolrfHFOYhGumEOBxe	3	STU	Artificial intelligence	t	\N
1880	235080	Waad Saeed Mostafa Saeed Khalil	235080@eru.edu.eg	$2b$12$w17H3s1yscN54IuzTNXb1.jmgPEs8gDMjACqfkhCdkEnK1DUQW0LC	3	STU	Artificial intelligence	t	\N
1881	235081	Malak Mohamed Hamdy Ahmed Nada	235081@eru.edu.eg	$2b$12$5otyfssgQHa2qhF.4dbsG.Yi8sYZx/YRE4u1FP0NlRqdpQPo.9ck2	3	STU	Artificial intelligence	t	\N
1882	235082	Abdelrahman Ahmed Mohamed Salama Mohamed	235082@eru.edu.eg	$2b$12$ZsLbREnItzhHeOA9SmfTNumMQG2QZaDUACqPNJ5g2lybbsUe10fjy	3	STU	Artificial intelligence	t	\N
1883	235083	Nouran Tawfik Farouk Tawfik Shaalan	235083@eru.edu.eg	$2b$12$T0DoofjvZW1ga0bejr6Y8OE9M6.gzKqiBvkKxlxAV3dyvf0oClrXG	3	STU	Artificial intelligence	t	\N
1884	235084	Shahd Ahmed Abdelshakour Mohamed Saqr	235084@eru.edu.eg	$2b$12$iig8I9IIFDfp/cf26qdeN.geaHMHvbL6QGosGiJ5nK6Sg6CZVsBCW	3	STU	Artificial intelligence	t	\N
1885	235086	Mohamed Haytham Mohamed Mohamed Ismail	235086@eru.edu.eg	$2b$12$erNkK2P2xYWKtWLPwsyfi.SR3n1nqzhniFYTOPY7EAYeCvwBf8k9.	3	STU	Artificial intelligence	t	\N
1886	235087	Mohamed Abdelnaby Mofid Younes Elzayat	235087@eru.edu.eg	$2b$12$8PuoTYEgTERtH3/Tr8Hm7OIp9XecfbJx9BnQPvgnejFQWNFbkP9g2	3	STU	Artificial intelligence	t	\N
1887	235089	Ahmed Hamdy Elmaamon Abdelfatah	235089@eru.edu.eg	$2b$12$MS8w8oMJPcqdDkxxPFMDiOTyLQm1HcgSClnED0bnQ2fH/bpSaFy0e	3	STU	Artificial intelligence	t	\N
1888	235091	Abdelrahman Saeed Abdelmonem Barakat	235091@eru.edu.eg	$2b$12$SUpGNzpwZO3wLLLw163WlObhCAckF2b7aA0Ahgd0OQPIvilatmst2	3	STU	Artificial intelligence	t	\N
1889	235093	Ahmed Adel Ahmed Mohamed Ali	235093@eru.edu.eg	$2b$12$isvr3uzYmW9k8ZG9CE7yiesMvAPj0b8RIw6JxQ84GFS.mFON5Wj7y	3	STU	Artificial intelligence	t	\N
1890	235095	Alaa Abdullah Fouad Abdullah Aboshanab	235095@eru.edu.eg	$2b$12$mvotV05fpSvwPA3HVf.Sxe.BTkUzdD3r.7hE4xCm07axSMbf6Au3S	3	STU	Artificial intelligence	t	\N
1891	235096	Mahmoud Mostafa Mahmoud Mohamed Abdelaziz	235096@eru.edu.eg	$2b$12$/HgKpthk0mad2SPIyRfChOqH06ztas0/WPFrhznviVqDSmTne0nvW	3	STU	Artificial intelligence	t	\N
1892	235098	Ahmed Mohamed Abdelatty Mohamed Elsayed	235098@eru.edu.eg	$2b$12$02eVxQlAXbQlakDkV1mb5OhOeRmt3id2ZQvyXfySB1EjLNSMbJcTy	3	STU	Artificial intelligence	t	\N
1893	235101	Sara Saad Abdelqader Mohamed Saad Shalaby	235101@eru.edu.eg	$2b$12$aw9YivFUMWJEyiCx95EtLu55kpaGDs3IJJQsgKs1WQXFJXKERJPzy	3	STU	Artificial intelligence	t	\N
1894	235102	Mohamed Nabil Fawzy Sayed Ahmed Gamil	235102@eru.edu.eg	$2b$12$SzLfRmv0L115dr/kJTPyAujJg1GvttC5W07e7L2.ndeCvZIs1IVn2	3	STU	Artificial intelligence	t	\N
1895	235103	Malak Diab Mohamed Zeidan Saad	235103@eru.edu.eg	$2b$12$bFBj2ojOjuqXBZtsRBxJKeu/s9LNpZE.Sl9A9FkQ25gCGcv6gC4H2	3	STU	Artificial intelligence	t	\N
1896	235104	Ahmed Mohamed Mohamed Elsherbeeny	235104@eru.edu.eg	$2b$12$mup7NA/nUl80MOep.SZgbOINzOydQXLyX2ZspVPayXXN3EbabJhTa	3	STU	Artificial intelligence	t	\N
1897	235105	Omar Ahmed Badawy Zaki	235105@eru.edu.eg	$2b$12$qbabP33W84eN1OErbP.CBOx21WYk3rmmOsRw7nU5IvWJs6oB0YgNK	3	STU	Artificial intelligence	t	\N
1898	235106	Serageldeen Omar Abdelaziz Mohamed Elsebaey	235106@eru.edu.eg	$2b$12$1GLZru1k9sKS6VA/06cLt.p0jeymXIykHxIOoQdTF/Zwc7WdHAaRG	3	STU	Artificial intelligence	t	\N
1899	235107	Magda Mohamed Rushdy Kotb	235107@eru.edu.eg	$2b$12$fGmdFkbruMwEkU1/9ukOfOgP5MRPnhWmyqTM3ZjX7E8LWQvbE2MDG	3	STU	Artificial intelligence	t	\N
1900	235109	Ahmed Bilal Mohamed Elsayed Harisha	235109@eru.edu.eg	$2b$12$G1Nz51uNX3GOd4KYPa/gFOyJr.UE42axOcer5kBpg3TLE1of6VPy2	3	STU	Artificial intelligence	t	\N
1901	235110	Menna Ahmed Abdelrahman Elsayed Hassan	235110@eru.edu.eg	$2b$12$2P0a5G4fPfPa2xjGFWuCfus9wELxvihUwpRfkzf1mZmmNVzwhPPeO	3	STU	Artificial intelligence	t	\N
1902	235111	Ali Sanad Ali Abdelwahab	235111@eru.edu.eg	$2b$12$EEvXSbs.CFAFKVcqwSeMJO/sGyCUa2BXqzNvY3W8ke1LYGyGxvg0u	3	STU	Artificial intelligence	t	\N
1903	235112	Abdelrahman Mohamed Elsayed IbrahimElbanna	235112@eru.edu.eg	$2b$12$h9LEvvq66PdXGSiVdcrRpOQu2d1.0hXjhN6Tbpvy9re3WevUQAGiK	3	STU	Artificial intelligence	t	\N
1904	235113	Ahmed Mohamed Dasoky Abdullah Harby	235113@eru.edu.eg	$2b$12$hfp574xgkX47z98ALPiEPezL4shUZZQsGIGSBcIef9ciyYpv1r/sa	3	STU	Artificial intelligence	t	\N
1905	235115	Mohamed Abdelwahab Mohamed Ibrahim Emara	235115@eru.edu.eg	$2b$12$YewUZb4kQ48eoM.F2Bk0/OUABIGV0WmvcwXe319ZPNUmrOlHFAvly	3	STU	Artificial intelligence	t	\N
1906	235116	Ammar Yasser Abdelfatah Zaki Ahmed	235116@eru.edu.eg	$2b$12$.OAKixsgQ2qtzn.lvy3avevZfczGnZvel7OnmF7abxNWen0stpJla	3	STU	Artificial intelligence	t	\N
1907	235119	Reem Yasser Fathy Ibrahim Omar	235119@eru.edu.eg	$2b$12$etqXolKF2S6rk1KOpilSyuRWc05yTxD1IA1LE0XjQAMFy6WdEi3Vm	3	STU	Artificial intelligence	t	\N
1908	235121	Ahmed Hafez Elsayed Mohamed Elsayar	235121@eru.edu.eg	$2b$12$7QHwpxmSkZs6BkkrO0lPyeUIDtpz51iFTFl4tHwHkbhGgYjHK1FUu	3	STU	Artificial intelligence	t	\N
1909	235122	Karim Ashraf Mohamed Munir Shaaban Mabrouk	235122@eru.edu.eg	$2b$12$dNUWiVMDdGgay..lj2a0FugFJfJmolxLTFi48mA4M0wkeLb.Wh92u	3	STU	Artificial intelligence	t	\N
1910	235123	Ali Mohamed Salaheldeen Mohamed Youssef	235123@eru.edu.eg	$2b$12$SpScQI.oLfPUL52sqHi78uNB9gUCJ.H2XHSYUwEpK5FYeRagoEdVq	3	STU	Artificial intelligence	t	\N
1911	235125	Rowan Mahmoud Fathy Mahmoud Ahmed	235125@eru.edu.eg	$2b$12$DDiis88M/6g58jlcrAzTau5JzhNHQe8fubwgXqRpsVNyEVp5qKJNW	3	STU	Artificial intelligence	t	\N
1912	235129	Amro Ahmed Gouda Gad	235129@eru.edu.eg	$2b$12$BYuVgrSrmjD5gC6b5IOQAOlupnBqUZLDj9x4hH5Ut57AfPkQc/rvO	3	STU	Artificial intelligence	t	\N
1913	235130	Shahd Mohamed Fadel Ismail Hassan	235130@eru.edu.eg	$2b$12$.Cfe2eE1fr4b5ToNsH3laeu9w5nO1CxogvWvvKcZgP1V55rlP.t6G	3	STU	Artificial intelligence	t	\N
1914	235131	Sherif Mohamed Boshra Badawy Mohamed	235131@eru.edu.eg	$2b$12$lsSYoDh1I7iYNy/JDAgFLOHdH9ZwI7yWMQzdnKM21eTVLHMLgtE/G	3	STU	Artificial intelligence	t	\N
1915	235133	Ahmed Atef Tawfik Ismail Hosseiny	235133@eru.edu.eg	$2b$12$lRB6bqGpiXAy9i1rrRkw5uroQZpcvUYlys2Yj8JKSxZuBzv203lUO	3	STU	Artificial intelligence	t	\N
1916	235135	Shahd Abdelhalim Fahmy Abdelhalim	235135@eru.edu.eg	$2b$12$PQ5iTgkRxSg1d02aWL/iTOWIbbDWiZ2o6tXYs7MuucLoXF4uiT8za	3	STU	Artificial intelligence	t	\N
1917	235137	Hend Walid Fawzy Abdelbasit	235137@eru.edu.eg	$2b$12$SUAlP0ZrIlsRBKIZZ3v1weaZwFA8WcWjAcDxgLYDQy31iPzq3I6le	3	STU	Artificial intelligence	t	\N
1918	235139	Karen Wadid Riyad Benjamin	235139@eru.edu.eg	$2b$12$LheHWxtLTDBUwbrXfmDyP.EbQqphrTaQOxbx3A83F/Jj/xHHFTLQ6	3	STU	Artificial intelligence	t	\N
1919	235144	Karim Abdellatif Abbas Mohamed Elsayed	235144@eru.edu.eg	$2b$12$yHZ7t.bGtIxLRnX4fOn1fO2ICAh2oUGMl42KwTWMJlR93n/6y/68G	3	STU	Artificial intelligence	t	\N
1920	235150	Alzahraa Abdullah Arafa Zaki Ali	235150@eru.edu.eg	$2b$12$XZCWJWXUt7NcD5w7ihEYXucXzwsDVGQebhi9Vchw/Bq30WNKaqgmy	3	STU	Artificial intelligence	t	\N
1921	235152	Fares Khamis Fares Mohamed Mohamed Ramadan	235152@eru.edu.eg	$2b$12$gh3wKKQKMIgKjJ3kKUgOruWuHZ7qYpnoejMuhftBI61hMeHCxjhfa	3	STU	Artificial intelligence	t	\N
1922	235153	Ahmed Salah Tawfik Othman Ali	235153@eru.edu.eg	$2b$12$RKcMZWXdcxbcVKli2r6D1e5DicnXM5qSbFIFddQQo4EvVH3Lo3jgW	3	STU	Artificial intelligence	t	\N
1923	235158	Sara Emad Mostafa Ahmed Abdrabo	235158@eru.edu.eg	$2b$12$7yt0Wx0yberMTCyJmkr06OqNpapfxwU3qijoSV4xGUc9YJ8Sth1aW	3	STU	Artificial intelligence	t	\N
1924	235159	Mohamed Ismail Mahmoud Aboibrahim	235159@eru.edu.eg	$2b$12$1Ynb/xJz0MGSo73tAKfIhucgMz36F91/ccOb3D8ZPBo9tjt04kHRe	3	STU	Artificial intelligence	t	\N
1925	235160	Hebatallah Bassem Mohamed Ali Morsy Ammar	235160@eru.edu.eg	$2b$12$UkflEgg.inuB/ig1D01dm.VqM2R31p4jRwGu9fUSzsJRsdEcLNImO	3	STU	Artificial intelligence	t	\N
1926	235165	Mahmoud Younes Ahmed Younes	235165@eru.edu.eg	$2b$12$TNYiDPPkmEWK4X0.HsmHr.3n/CPKNvkRgC4nCoG9ao2f0B0QM8iRG	3	STU	Artificial intelligence	t	\N
1927	235166	Salma Mohamed Helmy Mohamed Ragab	235166@eru.edu.eg	$2b$12$HwJESJZOvYcdDyASrnDGVufuGhJ7dRcouCt4WxD.33ax1qO6p6yqe	3	STU	Artificial intelligence	t	\N
1928	235168	Menna Walid Mohamed Abdelhamid Elshaer	235168@eru.edu.eg	$2b$12$fcxeE7ZPWkqtc1f47vGdN.wWdUaiE2opDH5Kdp1cHTr7yFFvqHkRO	3	STU	Artificial intelligence	t	\N
1929	235172	Ahmed Wael Abbas Elsayed Omar	235172@eru.edu.eg	$2b$12$NPyB2J3bEK2bXtXIzMUq/.kE1DW8GchQ671UZP1gjQgLXw51ht2na	3	STU	Artificial intelligence	t	\N
1930	235175	Fares Walid Mohamed Saadeldeen	235175@eru.edu.eg	$2b$12$3V5bUoDQiM/.3nmpVTo4feR4GfNemQbmyYZ2Wx.xna9CKz7ll4WOy	3	STU	Artificial intelligence	t	\N
1931	235178	Salma Emad Adel Elsayed	235178@eru.edu.eg	$2b$12$ZJ6DiGcvKVAQ04AMtrzTwOKtzUg7g64RWf3hS.TeumqPFT9JgYmFa	3	STU	Artificial intelligence	t	\N
1932	235179	Almuatasim Billah Ibrahim Abdelaaal Hassan Hussein	235179@eru.edu.eg	$2b$12$SNQXW0tKHGCquTDM9eVHPO2V9wCC8e2lFlBfvGTHJe3cDpEYTup0a	3	STU	Artificial intelligence	t	\N
1933	235180	Youssef Ibrahim Salem Ahmed Salem	235180@eru.edu.eg	$2b$12$CtDSCsFDD9sFzZSExk0ZDeMZK8Su8Wsfz6oiI6FY2/a0yVc0FbVgK	3	STU	Artificial intelligence	t	\N
1934	235183	Habiba Mohamed Abdelrahman Mohamed	235183@eru.edu.eg	$2b$12$Kam4z9fTcpjB3kqJlQ4VzOIjCJjsK3ILfMtqbUhSvum2BLP6dP7Sm	3	STU	Artificial intelligence	t	\N
1935	235186	Noha Khaled Mohamed Taha Elsayed Matar	235186@eru.edu.eg	$2b$12$PojQGVoHbnQjWzVdwh1iMuhN2On.UyG/92kDz6F1byioVSlxpuDJ2	3	STU	Artificial intelligence	t	\N
1936	235188	Shahd Emad Ali Awad Morad	235188@eru.edu.eg	$2b$12$S4cBnXeW5G8M/Lrr7pVTJenW4YiWNkTZ5SVcgofCoRaT0Os1dyEiu	3	STU	Artificial intelligence	t	\N
1937	235193	Ahmed Rateb Mohamed Abdelazim Amin	235193@eru.edu.eg	$2b$12$vFF6h2CgwIJzQBGo2Lazme1L6AxonLAoxuT45EGD3fGj.mbonUQUe	3	STU	Artificial intelligence	t	\N
1938	235194	Mohamed Medhat Naguib Abdellatif Aliwa	235194@eru.edu.eg	$2b$12$MKwU3EgTaufoS.PDDvN8rekcdOdPVRtedFNjo8VD0C9NR0d09r5AS	3	STU	Artificial intelligence	t	\N
1939	235198	Malak Ibrahim Mohamed Abulsaoud Hammouda	235198@eru.edu.eg	$2b$12$yCFAS74n/QRY5OINukCxhedXfJ0G7kctUAeQAi4O7SpcUO6vaxahW	3	STU	Artificial intelligence	t	\N
1940	235199	Youssef Amro Fahmy Mahmoud Hassan Doghaidy	235199@eru.edu.eg	$2b$12$eocWBDhACLyjRXuQrnRB1O0iPOi1FWgOJqBea.b/lp9jA3O.Gzx4e	3	STU	Artificial intelligence	t	\N
1941	235202	Mohamed Nagi Fathy Elsayed	235202@eru.edu.eg	$2b$12$Dk/n9IKgqkrEDcN7qEWCQOliWuCGpOgui52hgukfy0Sm5xU4svXg6	3	STU	Artificial intelligence	t	\N
1942	235205	Ahlam Hanna Wadea Girgis Salama	235205@eru.edu.eg	$2b$12$29rfoyWUzQrS50v03tmMO.ZTYmmCmy.TBo.g3uUwWkCclBoVJdzLq	3	STU	Artificial intelligence	t	\N
1943	235209	Hanan Ahmed Elsharkawy Elsayed Moussa	235209@eru.edu.eg	$2b$12$5G5z53.Ipqdi6lUAX/RlEOqSuCsPoVlTzvr7U.fSaPYlC68kuEvQ2	3	STU	Artificial intelligence	t	\N
1944	235210	Ahmed Hossam Elsayed Atia	235210@eru.edu.eg	$2b$12$51ZDagI36cOYA4vxRpxeKu2PaZ20Ne.lCvs.AGJfU90EBFDior.Qi	3	STU	Artificial intelligence	t	\N
1945	235212	Huwayda Ashraf Mostafa Ismail	235212@eru.edu.eg	$2b$12$7UCTvbiToOXYX2LUlX5N..LaBcvSyAQQFKkoWtle.pcH9nS0CB4Gu	3	STU	Artificial intelligence	t	\N
1946	235217	Ali Yassin Ali Qalba	235217@eru.edu.eg	$2b$12$hhNewSVDjsmym037it9PWOAGjot5f657zp9JK9i1312Phqt4qjiNm	3	STU	Artificial intelligence	t	\N
1947	235218	Youssef Yassin Ali Qalba	235218@eru.edu.eg	$2b$12$KM4PELEero51q/9hRz.OR.1oC7f9BzRSFlR9ryxTTcC4gx9d3I9pO	3	STU	Artificial intelligence	t	\N
1948	235219	Arwa Ahmed Elsayed Elsayed Elshamy	235219@eru.edu.eg	$2b$12$fSeigt7mPJVhVpIry3Typux1Mw8tiLGoQiuovZ3eO4zF6/8cU41Gi	3	STU	Artificial intelligence	t	\N
1949	235220	Mostafa Nasr Mostafa Mohamed Hassan	235220@eru.edu.eg	$2b$12$zWloTPOhu/GcHB9BY4IqV.STPAXQtEY6Q4nkWr4tPkxFW9bVDJJnC	3	STU	Artificial intelligence	t	\N
1950	235221	Hana Shady Ibrahim Elsayed Elhandawy	235221@eru.edu.eg	$2b$12$vtkL5FUCEe3OFxR1Oi16HOPFcgXDyAI7Q0uwk2uHUO7in/B4DQcUO	3	STU	Artificial intelligence	t	\N
1951	235222	Karim Hisham Ahmed Salah Elsayed Hassan	235222@eru.edu.eg	$2b$12$OGD5XqWE1JIz18I9cw1pLeMv2qrq.CPHF85aoobvQPaJLa7.DRLay	3	STU	Artificial intelligence	t	\N
1952	235223	Mohamed Ahmed Ibrahim Mohamed Ibrahim	235223@eru.edu.eg	$2b$12$81u5hXs6KjudPDcDLK0Mt..WhQT3pGjgnoIekBvUC0wIdBv9Fpxie	3	STU	Artificial intelligence	t	\N
1953	235226	Abdelhamid Omar Abdelhamid Wahba Alemeldeen	235226@eru.edu.eg	$2b$12$23NEJPPRVVVQ2r/wywV8wu3wU0kTmuSbZuCW7d2NFmG8k5c4O00JO	3	STU	Artificial intelligence	t	\N
1954	235228	Ahmed Reda Abdelaziz Abdelhamid	235228@eru.edu.eg	$2b$12$ssbsj3FtiY1Cl4q9rVvOw.bBsptlchNHVukOuIUGDpUCu8u0YKOjy	3	STU	Artificial intelligence	t	\N
1955	235231	Mohamed Elhady Salah Ramadan	235231@eru.edu.eg	$2b$12$7yLclrGpvGHoQUc7Sy.5BevtilTf9dyxYcI3GnEEb3xKgxWggLFfK	3	STU	Artificial intelligence	t	\N
1956	235232	Mohamed Hatem Mohamed Abdelmonem Farag	235232@eru.edu.eg	$2b$12$mb5udXpUg6hq1F/Bo.DJLeZwjl/ZVUoBRgn4hQCG4iSXvmWy3/AQy	3	STU	Artificial intelligence	t	\N
1958	235235	Mazen Ahmed Hamada Mohamed	235235@eru.edu.eg	$2b$12$n1YRQxDWBZfcSDlaaNtkOOt7QlQku8ZPutheNY1XSq/MA6p5TTCd2	3	STU	Artificial intelligence	t	\N
1959	235237	May Nady Abdelmonem Mohamed	235237@eru.edu.eg	$2b$12$KXTQXtI15GNEZ50stGsixu./GBMgJpwKYw1aYSnDuHoee1HFbkZ1C	3	STU	Artificial intelligence	t	\N
1960	235238	Nouran Sameh Ibrahim Ibrahim Issa	235238@eru.edu.eg	$2b$12$iMFny5qW4SMkrSNWRmAk6.fXgqsN1Mc.q6HIiufBJmnmWWYdvTyR2	3	STU	Artificial intelligence	t	\N
1961	235242	Rahma Walid Elsayed Abdelbasit Khodry	235242@eru.edu.eg	$2b$12$7aGJxI6dcOJniXAOGDGttO2VRxh3idY6fbRXH0OB48F5w5oKjKrSK	3	STU	Artificial intelligence	t	\N
1962	235243	Abdullah Khaled Abdelmaksoud Moussa Karim	235243@eru.edu.eg	$2b$12$PochwfZEw3q0wYWMDZGae.UdSjNlES8Fq8RcSYFJquLE9gTuB3.h2	3	STU	Artificial intelligence	t	\N
1963	235246	Youssef Walid Abdelhamid Mostafa	235246@eru.edu.eg	$2b$12$0.ikCUh.yq740w3FsYv1Tu.BjiH3Dz5rcPK9PSus2.WiJ48vphaAW	3	STU	Artificial intelligence	t	\N
1964	235250	Khaled Amro Mohamed Salem Helwa	235250@eru.edu.eg	$2b$12$wh..mwEbamEQFJRgRU4UIOBK6q2mk3pC3e5cATBR4OhZ0ebxwsx4i	3	STU	Artificial intelligence	t	\N
1965	235252	Marina Samy Ezb Helmy Ezb	235252@eru.edu.eg	$2b$12$ag2JHluzq.81zR/Ft51.GOSeleW.bhr.czrX3Hyv9HflYFfXnqDrC	3	STU	Artificial intelligence	t	\N
1966	235254	Abobakr Abdelfatah Elsayed Abdelfatah Elrashidy	235254@eru.edu.eg	$2b$12$2I5VQDvks1MbJKp0D6ES3.10gfHyQRNMD0ProOoctz21wdhKM6qDK	3	STU	Artificial intelligence	t	\N
1967	235257	Mohamed Elsayed Ragab Ibrahim	235257@eru.edu.eg	$2b$12$KCOa95Nyb/nHMs8mRik4yeDLslmUtpph4JW6JkeIu9MtYMYx7nhiy	3	STU	Artificial intelligence	t	\N
1968	235258	Mohamed Omar Abdelmoumin Mahmoud Elkammar	235258@eru.edu.eg	$2b$12$5h3ZPSJMXdrT0h1knfpOHuFwPc2g8hpNQbObCzmO.N7.YZ2DzEyD6	3	STU	Artificial intelligence	t	\N
1969	235261	Abdullah Aladdin Ahmed Asem Ali Fouad	235261@eru.edu.eg	$2b$12$AiYQlYUjxQWBt604dJfOEugMD26oRqjTYSKPs.MLzKBxnuEoSL/dy	3	STU	Artificial intelligence	t	\N
1970	235262	Ahmed Hassan Taha Ali Ibrahim	235262@eru.edu.eg	$2b$12$pqoqJYRAwm5Rwtdsya1VXuhoIiFlOQ/8nx9N0hCzKcTjMGlsefBUi	3	STU	Artificial intelligence	t	\N
1971	235263	Mohamed Mahfouz Abdelsadek Abdelhafez Ali Gaber	235263@eru.edu.eg	$2b$12$4q99cWc19zN/r19Y.0K06uOxFyLJTwwQu.QUFj7gXPj8qmT3V3iIK	3	STU	Artificial intelligence	t	\N
1972	235264	Mostafa Makhlouf Kamel Rostom Mohamed Hussein	235264@eru.edu.eg	$2b$12$eHNmV1B0sbM7FRnUcRZ2hOTBMo5u0DRpHTjw13dzwvlXMlNBkB8e.	3	STU	Artificial intelligence	t	\N
1973	235265	Malak Ahmed Abdessalam Hassan	235265@eru.edu.eg	$2b$12$lUXLxBODYQODO6fHf0FRTOL2bBTrh6cbLgEykvTMXitr8sLa3.WIy	3	STU	Artificial intelligence	t	\N
1974	235267	Mohamed Abdelmonem Elsayed Shahin Ali	235267@eru.edu.eg	$2b$12$h37bEKtTwgGH2CEJTxMSr.VoBeopevzExR5gt98FWMvvqYUhsw5v6	3	STU	Artificial intelligence	t	\N
1975	235268	Mayra Medhat Rofael Fahmy	235268@eru.edu.eg	$2b$12$eSnI1wDAiPnJEhcIf9xkgOgZURpgTL3nVBKEaUBMP4NePX4EauZ9m	3	STU	Artificial intelligence	t	\N
1976	235269	Menetallah Ali Abdelmuttalib Mohamed	235269@eru.edu.eg	$2b$12$hsfeFdYeB5I6R6eYg2TPyOBgdmTQBgP3igUPvXcpRifscXLdzjay6	3	STU	Artificial intelligence	t	\N
1977	235271	Mostafa Othman Hussein Atia Hassan	235271@eru.edu.eg	$2b$12$BkYfjQRlOi4N2989w89Xq.3rev3TjA7ryRcQD/58wWS7X/cXUEtXG	3	STU	Artificial intelligence	t	\N
1978	235273	George Sameh Refaat Marzouk	235273@eru.edu.eg	$2b$12$tpEJpdGlnCjfCXADad1Hge3WrJOjblCiWoo3QEOR4234m.RsJLMJu	3	STU	Artificial intelligence	t	\N
1979	235278	Mohamed Hany Mostafa Ali Aboshanab	235278@eru.edu.eg	$2b$12$4/8baNeIb9dEXbRa0QnSmeAjoCqR1OHQ1SVzQAG52mVw8sa9MERTe	3	STU	Artificial intelligence	t	\N
1980	235279	Shimaa Farag Saeed Mohamed Hassan	235279@eru.edu.eg	$2b$12$rZfllAODnz5pfp0h/xgDK.5Qat9pUu7I61whOZE4GdwSql1csdegG	3	STU	Artificial intelligence	t	\N
1981	235284	Menetallah Ezzat Elsayed Issa Elsheikh	235284@eru.edu.eg	$2b$12$xdGPHc5Sf2DZvRP.DBVfFeZ0dEWHPj5uzz9FP/9v6NU.KQcIpfNA6	3	STU	Artificial intelligence	t	\N
1982	235286	Sondos Ahmed Fathy Mostafa Issa	235286@eru.edu.eg	$2b$12$yDYlXD15GrUSCVfv9D460u3QwjZe4mp3Q.ER/NtBoOfngSi34oP6O	3	STU	Artificial intelligence	t	\N
1983	235294	Mahmoud Atef Mahmoud Elsayed Mostafa	235294@eru.edu.eg	$2b$12$Dl3gmVUso6dc2SKvlVl3Y.kyTf1riaDUp5iaNMiwf9MLl.pweOwzO	3	STU	Artificial intelligence	t	\N
1984	235295	Bola Emad Sedky Tawfik	235295@eru.edu.eg	$2b$12$xMdpEB2uW8Ra9Jgn8TBQwuoL3gBeF58mr1lZ6kKnl4n1qWN5NOaji	3	STU	Artificial intelligence	t	\N
1985	235296	Mohamed Alaaddin Elsayed Hashem Elazazy	235296@eru.edu.eg	$2b$12$uOpb8lX//P1zOiHWfyDTDOzuGMFjM1TKXLPg0QVQYZg5dnFxRhu/W	3	STU	Artificial intelligence	t	\N
1986	235300	Alaa Medih Gaber Abdelnaby Hassaneen	235300@eru.edu.eg	$2b$12$fJXQzuQ1y7SR1LLxmS.T3OVC5wDT2h5rXc.4KMPeVglc/enn0JIMa	3	STU	Artificial intelligence	t	\N
1987	235302	Arwa Atef Habbashy Mohamed	235302@eru.edu.eg	$2b$12$VAGtjm3bHIJRuuxEJ6ytUOOA.PgTt7OAaWPog4oHWHgZ2pvRYDEDC	3	STU	Artificial intelligence	t	\N
1988	235305	Rahaf Elsayed Elnagdy Mohamed Abdelkarim	235305@eru.edu.eg	$2b$12$ls2xJuycZ8cAcqX1HmNExenqHNFeqzNECSAvb1NdIzqmn0K0IJrpW	3	STU	Artificial intelligence	t	\N
1989	235311	Malak Alaaddin Mohamed Abdelmohsen Moghith	235311@eru.edu.eg	$2b$12$j9.3TJ9tO1pAk6J53Xo3I.HjzzHZz3ZQrvdlyyuBhxglzGHVCo0tu	3	STU	Artificial intelligence	t	\N
1990	235315	Mohamed Alaa Mohamed Amer	235315@eru.edu.eg	$2b$12$dLHuUAXhMbw7ti9tQ/e6QeRuYdAnySD2niMFhrhmb3l.BvX6g4Hjm	3	STU	Artificial intelligence	t	\N
1991	235317	Mohamed Alaa Mohamed Abdelrazek Ali	235317@eru.edu.eg	$2b$12$TDEAUziDiaYY1pYX9I7sUOzjLppKJX0pQINrY.oEEUJa17nNgVtXy	3	STU	Artificial intelligence	t	\N
1992	235318	Bassem Mohamed Ezzalregall Elsayed Ramadan	235318@eru.edu.eg	$2b$12$6xEhw18R7Q75iEhgEb7U8ehYD8B5/NMnrFmmh0hGf.fy.NPyXkWge	3	STU	Artificial intelligence	t	\N
1993	235319	Nada Hossam Rizk Allam	235319@eru.edu.eg	$2b$12$Eq6EQjGX9j4OMi6P7AWY6.w2V.51XPETYStGBqm2YJrszIhmFI8iS	3	STU	Artificial intelligence	t	\N
1994	235320	Rahma Gamal Kamal Ahmed Fareg Oun	235320@eru.edu.eg	$2b$12$FJgiTk7Q8AAA3ieoxG0r9.9zb4aq.Ia2TmTfFXo6v21.byJdo.Neq	3	STU	Artificial intelligence	t	\N
1995	235322	Ruaa Ahmed Mahmoud Mohamed Helmy Mahmoud	235322@eru.edu.eg	$2b$12$tWqQdBQOe4za9uImYj4o1epRJV2Q2knRKBvoWT/TCUlMA1dYDQUQe	3	STU	Artificial intelligence	t	\N
1996	235326	Nourhan Mimi Abdessalam Mansour Elsawalhy	235326@eru.edu.eg	$2b$12$e1TtFtPmE04m2XvRIIFSHeaFdZRx2dbzNhbC5NRsBbh4h9s6IIAUO	3	STU	Artificial intelligence	t	\N
1997	235327	Molham Ahmed Shawky Seddik Afiffy	235327@eru.edu.eg	$2b$12$6/cv7xeFPhzrZLphFgcTWeq6.g5uklV1PzhfB3EIj5JguvqlRvCQq	3	STU	Artificial intelligence	t	\N
1998	235328	Seifeldeen Mohamed Mohamed Issa	235328@eru.edu.eg	$2b$12$nheywO7ikOaCr3LLcQQVku/QpZ/06WY1pe2ZDnEjge3x.jiuws1nC	3	STU	Artificial intelligence	t	\N
1999	235333	Mina Mamdouh Daoud Haneen	235333@eru.edu.eg	$2b$12$Gd5MI6tV8ubwDyzNmJgGXesxUacwK8vJdX.tjwk5NI0OkflnxaL1u	3	STU	Artificial intelligence	t	\N
2000	235334	Giuliana Edward Henry Georgy	235334@eru.edu.eg	$2b$12$HJiVdUF9XWUrEdSEnIHOK.HnNJnZ.20MHFgOmRfOwt4x17IiLjENK	3	STU	Artificial intelligence	t	\N
2001	235338	Moaz Mohamed Abulfotouh Elsayed Hassan	235338@eru.edu.eg	$2b$12$IeBuVntbUgVi.oe0d.QbkOMENx7NkqLN3mvgJdebTU8lIVTCVk83m	3	STU	Artificial intelligence	t	\N
2002	235339	Youssef Ibrahim Bilal Hassan	235339@eru.edu.eg	$2b$12$VANwPRlaBTYaAw60fPcqNO0lYXxMAUo0KMrKSHueU8IoomX/NM20a	3	STU	Artificial intelligence	t	\N
2003	235340	Mahmoud Dasoky Elsayed Mohamed Nasr	235340@eru.edu.eg	$2b$12$7lYUr4odROEnVx./0trhXuW30F.HzzbTkIBI4AYWMF.u.53M9CxLq	3	STU	Artificial intelligence	t	\N
2004	235341	Omar Emad Ali Shaaban	235341@eru.edu.eg	$2b$12$YTWEAySKXAjQdOdXjKkOEuiuFQMckSN2s0imcnNcfLAdqCLBcMp8O	3	STU	Artificial intelligence	t	\N
2005	235343	Hagar Ahmed Hamdy Qandil Elfiky	235343@eru.edu.eg	$2b$12$6fZ8c.28kvOncZxXfl7hS.tn3xMobLO4ixtmX6pSsWfSOSa0p8zj6	3	STU	Artificial intelligence	t	\N
2006	235352	Maged Mafreh Mohamed Atia Gunaidy	235352@eru.edu.eg	$2b$12$lNn1eZokZJqamoH8aQEs8u4koRU6UrnXV10Dxn/7QD6o/WkJZAXQS	3	STU	Artificial intelligence	t	\N
2007	235359	Kyrellos Amin Samir Amin Soliman	235359@eru.edu.eg	$2b$12$eJ..E6nCdnnf0dVitgqdm.zqMPtVtIVGPWNboPjYIku9i4UTbO8W6	3	STU	Artificial intelligence	t	\N
2008	235360	Basmala Adel Mohamed Elhosseiny Awad	235360@eru.edu.eg	$2b$12$GaCCZzn2cJB.aUyZXWpPR.Bkbm4xsAefMnATs8TgzueJmbQqPfgVy	3	STU	Artificial intelligence	t	\N
2009	235362	Menetallah Maher Mohamed Hassan	235362@eru.edu.eg	$2b$12$nIjwapj0w2VyTGeoMgBhE.t83kgEfhjkBjjCmyP/e1klYXeeYjcOi	3	STU	Artificial intelligence	t	\N
2010	235363	Karim Ahmed Ibrahim Ahmed Hegazy	235363@eru.edu.eg	$2b$12$G.gIaW9qxiex7DIIGLYMleUbFKxVW.IKnG4xaeUPvL/oI2i8xKsGS	3	STU	Artificial intelligence	t	\N
2011	235365	Youssef Mohamed Hamed Mohamed Awad	235365@eru.edu.eg	$2b$12$XgpDXHsfxFqEbIqMcZx.OeCXXmBKhNKg7yAZmEtcBRfPjZR6fNRVK	3	STU	Artificial intelligence	t	\N
2012	235367	Alzahraa Omar Mohamed Shaker Eydarous Elakhras	235367@eru.edu.eg	$2b$12$fEnsuQANqtybOUlXAgfpeORchJyQGY/GwUhMJmY7j8aXlo5buuVke	3	STU	Artificial intelligence	t	\N
2013	235372	Abdelrahman Kamel Mohamed Moez	235372@eru.edu.eg	$2b$12$/TKx.eSHY1oqQCYNDLB55OLu5taQYvl2KUG4e3JJLGSPqGW9Dsgz6	3	STU	Artificial intelligence	t	\N
2014	235373	Mahmoud Mohamed Ahmed Mahmoud Mohamed Ellobody	235373@eru.edu.eg	$2b$12$toTIiNhtxTKYtweTpHpz9OK7N9bVQ2KB0BiDAl6DH0aRyZNBLyxJ6	3	STU	Artificial intelligence	t	\N
2015	235375	Rowan Islam Ahmed Elsayed Gadallah	235375@eru.edu.eg	$2b$12$l5aOZegPCMdwOK/f.Ieqn.fkNSlpqL0YTKaBLil2mHQuSQGCPWqSW	3	STU	Artificial intelligence	t	\N
2016	235385	Alaa Ayman Mohamed Fathy Abdelrahman	235385@eru.edu.eg	$2b$12$Fu1xmTCzEqSBw8hscnPgRum0J3J5PHXVn4Dv/eLQSHFB0eUkd2SRC	3	STU	Artificial intelligence	t	\N
2017	235389	Radwa Mohamed Raafat Ali Hegazy	235389@eru.edu.eg	$2b$12$illT5DGKRM12ThYQppfy/Od16eKKp.efpSYR3fRcPsRbO9ZPZ5Ew2	3	STU	Artificial intelligence	t	\N
2018	235393	Julia Hany Shaker Helium Harby	235393@eru.edu.eg	$2b$12$SJ9LcrrH633Et0JRxvpvkuUN748GdIMKIvp102wVPMab8k6oQw8zu	3	STU	Artificial intelligence	t	\N
2019	235395	Osama Youssef Mohamed Mohamed Youssef	235395@eru.edu.eg	$2b$12$TEB9ULcPnoI0A4SFfxA7COqYjVh5KqdJLNL7V/iMksV3.xTtj7x3K	3	STU	Artificial intelligence	t	\N
2020	235398	Mariam Amro Fouad Abbas Farid	235398@eru.edu.eg	$2b$12$BOUweYpAjUxOAErXzVEAD.Jr7Zcu5p2egoYkvsBxu8y6F4QJoyOL.	3	STU	Artificial intelligence	t	\N
2021	235399	Tasbeeh Mahmoud Elsayed Elbadawy Mahmoud	235399@eru.edu.eg	$2b$12$nhkpFsHrp96BEKGEi5XMJuEWvEULhh5bzw/qrZd4NF/T8qShlmDxi	3	STU	Artificial intelligence	t	\N
2022	235404	Thomas Ihab Abdelmasseh Gibran	235404@eru.edu.eg	$2b$12$5fmAH1sRrWMpfo2tHDN70./7pXruGpWkK2rDEome4Jbp8uelYsmfu	3	STU	Artificial intelligence	t	\N
2023	235406	Mahmoud Hussein Hussein Mohamed	235406@eru.edu.eg	$2b$12$jPflKG6k9m0GMaRfmy6ntOEjjyi8AwkJeAuO1er9kgIieqyxEngSO	3	STU	Artificial intelligence	t	\N
2024	235408	Omar Hamada Mahmoud Ali Mohamed	235408@eru.edu.eg	$2b$12$hU1SpB6E6uE.B5J1DOecaOP8S7PulCJBVGmRBN0PmHP4tVgHxTKT.	3	STU	Artificial intelligence	t	\N
2025	235411	Rahma Ismail Abobakr Hussein Karamelah	235411@eru.edu.eg	$2b$12$flfmnQiZsUqFKOp7lIICVepI8DAOSU4TkX04guYnSl2AtByXKM06i	3	STU	Artificial intelligence	t	\N
2026	235415	Rodina Amro Hassan Ahmed Morsy Awad	235415@eru.edu.eg	$2b$12$Ne2fnJJeByPTAwNJtOkdZe6ZDz7i6O1MU2WdwGFMZqrDkytNZJpzC	3	STU	Artificial intelligence	t	\N
2027	235417	Adam Akram Saad Mohamed	235417@eru.edu.eg	$2b$12$.LUr/rLrsIlvbDR6L58v9.HSE7ZM3vOovXdfCAK0XiFHTDCq2aatm	3	STU	Artificial intelligence	t	\N
2028	235418	Mohamed Nasr Yassin Elsagher	235418@eru.edu.eg	$2b$12$aGRdSYSk42N6TS1AnkgiVOdJRIJGvFJrG6uDMa/uRnZEFNIjtW/ee	3	STU	Artificial intelligence	t	\N
2029	235422	Mohamed Rafat Omar Youssef Mekawy	235422@eru.edu.eg	$2b$12$B5tVPQr7vPUAR8D3hPaj9.b.oRIDoW4kDpIDNi6fuIN26Mmz1K1va	3	STU	Artificial intelligence	t	\N
2030	235423	Ashraf Ahmed Abdellatif Ahmed Elnasherty	235423@eru.edu.eg	$2b$12$BCp2paICY0zVcTbSUtaLFO4Q20aj2glUA7F.1wjNSKKPC5dFLr9xS	3	STU	Artificial intelligence	t	\N
2031	235426	Ahmed Mohamed Abdelkarim	235426@eru.edu.eg	$2b$12$8Paagy58wBRxvnVczfBuY.G5rqiN.rdvvbBgd03LLw17gHpN0w19O	3	STU	Artificial intelligence	t	\N
2032	235427	Mona Mohamed Awad Mohamed	235427@eru.edu.eg	$2b$12$.c4qJrbjCyPu4M9Cd11aAeZjSQ0gDKsZGNICK4COENVxZrmE/im12	3	STU	Artificial intelligence	t	\N
2033	235433	Sudail Mohamed Taha Abdelhalim Mohamed	235433@eru.edu.eg	$2b$12$y1FhG8IBGsnPPi9JOSp4uu.T7WLe3OohgbPBnAGECHW1y93z/8ozS	3	STU	Artificial intelligence	t	\N
2034	235434	Hagar Khaled Atia Mohamed Atia	235434@eru.edu.eg	$2b$12$2/kbNymVr7p2/xhFrkCswu5Mi4kBadj7fgrRU1yq50GscChMCgH8K	3	STU	Artificial intelligence	t	\N
2035	235435	Zahra Khaled Ahmed Elsayed Yassin	235435@eru.edu.eg	$2b$12$s2oLkIgUWyNzZJrQr08S1e10WLhRVVKDvPvqGse0dp1lpX6PPfIbG	3	STU	Artificial intelligence	t	\N
2036	235437	Badr Youssef Mohamed Youssef	235437@eru.edu.eg	$2b$12$7DEtrUT1dFX9LjndUBxLHumXFDMsyyjbdlgG2Ds21k2TGZVC/SAIC	3	STU	Artificial intelligence	t	\N
2037	235438	Basma Atef Farid Mokhtar Abodasoky	235438@eru.edu.eg	$2b$12$kCtfjTuoeZ.UvDUqDYFXg.JhrEOc3/gKRZ0vxa0ASlXL6D0mEZYJu	3	STU	Artificial intelligence	t	\N
2038	235439	Mohamed Abdelaziz Etres Abdelaziz	235439@eru.edu.eg	$2b$12$AJaeziPwGK2lAO3jPAK2ReSFZ3OlfOclT6IQqlHSxMxQ4mZIJFvN2	3	STU	Artificial intelligence	t	\N
2039	235442	Abdullah Khaled Mohamed Saber Abdelmotey	235442@eru.edu.eg	$2b$12$6PY6OASMOoBS6dJoZQFcH.mw50GoFpblrQKCsym7sf.sfLg.RtwsW	3	STU	Artificial intelligence	t	\N
2040	235443	Sara Mahmoud Hamdy Hassaneen Othman	235443@eru.edu.eg	$2b$12$PcUaAP9Pw5nqgfriQjsgNOROhzXB89oDU8OavetB6lDkzNk.Tx3V.	3	STU	Artificial intelligence	t	\N
2041	235444	Taqwa Mohamed Abdelaaal Ahmed	235444@eru.edu.eg	$2b$12$rnNGOdEaqChKB9V2IN1xye1M1WWvHuKCGV9kH3ePigWT7RhK2AksC	3	STU	Artificial intelligence	t	\N
2042	235446	Rowan Reda Saeed Abdelsadek	235446@eru.edu.eg	$2b$12$z1WAe9enw5U1GTAGag8B3upc7O/LTLXfNM35eW1gkQLOYiZB59/4.	3	STU	Artificial intelligence	t	\N
2043	235447	Ahmed Sherif Mahmoud Ahmed Mahmoud	235447@eru.edu.eg	$2b$12$oP12MtK1yMtK11eC9jiiIOR6b6Ek9c05042RLOolMzTNAymiCHVvS	3	STU	Artificial intelligence	t	\N
2044	235451	Mohamed Ibrahim Elsayed Ahmed Rashed	235451@eru.edu.eg	$2b$12$loY5llo8tquUE0yiFCOFqOA7QAUkjtjLQHWG.TMXrfWKTNOV8OkIG	3	STU	Artificial intelligence	t	\N
2045	235456	Amro Moaz Fakhry Khalil Shahwan	235456@eru.edu.eg	$2b$12$eRL64tMpHaz.7f/fUSE5UOpob3Vd5HSzBvh8IQicEuoP03JzpoRj6	3	STU	Artificial intelligence	t	\N
2046	235458	Omar Mostafa Abdelmonem Mohamed Gabellah	235458@eru.edu.eg	$2b$12$85TRb1AugLaFlHn8wpaIGOFt9PjT7Le0CX.2zTAZoQx4uUOQ.Cjrq	3	STU	Artificial intelligence	t	\N
2047	235459	Roqaya Hussein Abdessalam Yamany	235459@eru.edu.eg	$2b$12$0byDOz4uW6cJcxo7.m3nP.ux6GcIafmL0CulTv1Ec17cfurT6/Lra	3	STU	Artificial intelligence	t	\N
2048	235462	Malek Magdy Kamal Hegag	235462@eru.edu.eg	$2b$12$58r.6FvrmTRVO2JDiNaqj.fdc6kbqSC86z6gEYNNAt2.lpsNJLyuW	3	STU	Artificial intelligence	t	\N
2049	235463	Ashraf Mohamed Abdellatif Farag	235463@eru.edu.eg	$2b$12$4chrdq3C4FpzcLZi/BV18.ImHDVVtWZ.Eum2V88rCjmViw7mmRTGi	3	STU	Artificial intelligence	t	\N
2050	235464	Omar Zakaria Abdessami Mohamed Issa	235464@eru.edu.eg	$2b$12$ynDUKH90rBgl9MzVadxd1e1DytPe0SqR9N9qvClQ/Gzs54wM37NuO	3	STU	Artificial intelligence	t	\N
2051	235467	Mohamed Khater Abdullah Ibrahim Hassan	235467@eru.edu.eg	$2b$12$Jk2n1cNKvRgLuwz0hoFN4etnAyr0rZgZYvrQkSExW2rSFPQExWYri	3	STU	Artificial intelligence	t	\N
2052	235469	Mohib Abobakr Sherif Nour	235469@eru.edu.eg	$2b$12$sxcNj2SGQLslp.SmDzUDOOetg9/BM0H3z3toJ1ym3slzmTIKIiKhG	3	STU	Artificial intelligence	t	\N
2053	235473	Donia Nasr Elsayed Hussein	235473@eru.edu.eg	$2b$12$voZ17xcob6Vu95qvvc0S1.Q6zfdcaO7aHnSrSgrhABQGBwFq5UK6y	3	STU	Artificial intelligence	t	\N
2054	235476	Abdelrahman Mohamed Abdelrahman Elmuslemy	235476@eru.edu.eg	$2b$12$cOTCBR6HquFjXt5gSqH58eAVxH8oPBP7OS..pCeJ6d8bL0wcH9fJe	3	STU	Artificial intelligence	t	\N
2055	235477	Mohamed Hatem Abdelaaal Mohamed Abdelaaal	235477@eru.edu.eg	$2b$12$3JIomcA7kn.08hjHeOKry.jtCYwxtOY9bOLHctdFYXMwhY4u.dYsO	3	STU	Artificial intelligence	t	\N
2056	235478	Rahma Ahmed Ibrahim Mosaylhy	235478@eru.edu.eg	$2b$12$Bm/WEjdNCKDRS4jNTlo0runiNAVg9puDQ4jJKELDT6io850nRG/ma	3	STU	Artificial intelligence	t	\N
2057	245046	Mohanad Gamal Reda Shabana	245046@eru.edu.eg	$2b$12$nNjI2ChmLtl5VDMTP1v2lOy/D651Np2OGBZ8q3hC1vXQLThBZqZCG	3	STU	Artificial intelligence	t	\N
2058	245435	Ziad Ahmed Soliman Mohamed Mohamed	245435@eru.edu.eg	$2b$12$siG5qawJp6bwYIhvIkcJF.P/Gmwo7Z.IjgrI4OhesaUI0OFLxrmcW	3	STU	Artificial intelligence	t	\N
2059	245473	Menetallah Mohamed Abdelmaged Mohamed Elsayed	245473@eru.edu.eg	$2b$12$Fcjg194Q1yqcmI5SBD/nj.wUGDjXsWXlK0ci60oh7Vcaa4JR7yN72	3	STU	Artificial intelligence	t	\N
\.


--
-- Name: announcement_reads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.announcement_reads_id_seq', 119, true);


--
-- Name: announcement_target_users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.announcement_target_users_id_seq', 9, true);


--
-- Name: announcements_announcement_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.announcements_announcement_id_seq', 80, true);


--
-- Name: assignments_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.assignments_assignment_id_seq', 15, true);


--
-- Name: chat_history_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.chat_history_chat_id_seq', 52, true);


--
-- Name: material_files_file_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.material_files_file_id_seq', 48, true);


--
-- Name: material_material_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.material_material_id_seq', 1, false);


--
-- Name: material_student_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.material_student_id_seq', 299, true);


--
-- Name: material_teacher_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.material_teacher_id_seq', 6, true);


--
-- Name: pinned_conversations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pinned_conversations_id_seq', 3, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 2059, true);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: announcement_reads announcement_reads_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_pkey PRIMARY KEY (id);


--
-- Name: announcement_target_users announcement_target_users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_target_users
    ADD CONSTRAINT announcement_target_users_pkey PRIMARY KEY (id);


--
-- Name: announcements announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_pkey PRIMARY KEY (announcement_id);


--
-- Name: assignments assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_pkey PRIMARY KEY (assignment_id);


--
-- Name: chat_history chat_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_history
    ADD CONSTRAINT chat_history_pkey PRIMARY KEY (chat_id);


--
-- Name: material_files material_files_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_files
    ADD CONSTRAINT material_files_pkey PRIMARY KEY (file_id);


--
-- Name: material material_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material
    ADD CONSTRAINT material_pkey PRIMARY KEY (material_id);


--
-- Name: material_student material_student_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_student
    ADD CONSTRAINT material_student_pkey PRIMARY KEY (id);


--
-- Name: material_teacher material_teacher_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_teacher
    ADD CONSTRAINT material_teacher_pkey PRIMARY KEY (id);


--
-- Name: pinned_conversations pinned_conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pinned_conversations
    ADD CONSTRAINT pinned_conversations_pkey PRIMARY KEY (id);


--
-- Name: announcement_target_users uq_ann_target_user; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_target_users
    ADD CONSTRAINT uq_ann_target_user UNIQUE (announcement_id, user_id);


--
-- Name: announcement_reads uq_announcement_reads_user_ann; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT uq_announcement_reads_user_ann UNIQUE (user_id, announcement_id);


--
-- Name: pinned_conversations uq_pinned_user_partner; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pinned_conversations
    ADD CONSTRAINT uq_pinned_user_partner UNIQUE (user_id, partner_id);


--
-- Name: user_type user_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_type
    ADD CONSTRAINT user_type_pkey PRIMARY KEY (code);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_uni_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_uni_code_key UNIQUE (uni_code);


--
-- Name: ix_announcements_announcement_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_announcements_announcement_id ON public.announcements USING btree (announcement_id);


--
-- Name: ix_assignments_assignment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_assignments_assignment_id ON public.assignments USING btree (assignment_id);


--
-- Name: ix_chat_history_chat_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_chat_history_chat_id ON public.chat_history USING btree (chat_id);


--
-- Name: ix_material_files_file_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_material_files_file_id ON public.material_files USING btree (file_id);


--
-- Name: ix_material_material_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_material_material_id ON public.material USING btree (material_id);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: ix_users_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_user_id ON public.users USING btree (user_id);


--
-- Name: announcement_reads announcement_reads_announcement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_announcement_id_fkey FOREIGN KEY (announcement_id) REFERENCES public.announcements(announcement_id);


--
-- Name: announcement_reads announcement_reads_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: announcement_target_users announcement_target_users_announcement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_target_users
    ADD CONSTRAINT announcement_target_users_announcement_id_fkey FOREIGN KEY (announcement_id) REFERENCES public.announcements(announcement_id) ON DELETE CASCADE;


--
-- Name: announcement_target_users announcement_target_users_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_target_users
    ADD CONSTRAINT announcement_target_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: announcements announcements_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(user_id);


--
-- Name: announcements announcements_target_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_target_course_id_fkey FOREIGN KEY (target_course_id) REFERENCES public.material(material_id);


--
-- Name: announcements announcements_target_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_target_student_id_fkey FOREIGN KEY (target_student_id) REFERENCES public.users(user_id);


--
-- Name: assignments assignments_announcement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_announcement_id_fkey FOREIGN KEY (announcement_id) REFERENCES public.announcements(announcement_id);


--
-- Name: assignments assignments_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(user_id);


--
-- Name: assignments assignments_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.material(material_id);


--
-- Name: chat_history chat_history_receiver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_history
    ADD CONSTRAINT chat_history_receiver_id_fkey FOREIGN KEY (receiver_id) REFERENCES public.users(user_id);


--
-- Name: chat_history chat_history_reply_to_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_history
    ADD CONSTRAINT chat_history_reply_to_id_fkey FOREIGN KEY (reply_to_id) REFERENCES public.chat_history(chat_id);


--
-- Name: chat_history chat_history_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_history
    ADD CONSTRAINT chat_history_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(user_id);


--
-- Name: material_files material_files_announcement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_files
    ADD CONSTRAINT material_files_announcement_id_fkey FOREIGN KEY (announcement_id) REFERENCES public.announcements(announcement_id);


--
-- Name: material_files material_files_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_files
    ADD CONSTRAINT material_files_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(user_id);


--
-- Name: material_files material_files_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_files
    ADD CONSTRAINT material_files_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.material(material_id);


--
-- Name: material_student material_student_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_student
    ADD CONSTRAINT material_student_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.material(material_id);


--
-- Name: material_student material_student_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_student
    ADD CONSTRAINT material_student_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: material_teacher material_teacher_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_teacher
    ADD CONSTRAINT material_teacher_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.material(material_id);


--
-- Name: material_teacher material_teacher_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_teacher
    ADD CONSTRAINT material_teacher_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: pinned_conversations pinned_conversations_partner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pinned_conversations
    ADD CONSTRAINT pinned_conversations_partner_id_fkey FOREIGN KEY (partner_id) REFERENCES public.users(user_id);


--
-- Name: pinned_conversations pinned_conversations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pinned_conversations
    ADD CONSTRAINT pinned_conversations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: users users_type_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_type_code_fkey FOREIGN KEY (type_code) REFERENCES public.user_type(code);


--
-- PostgreSQL database dump complete
--

\unrestrict OPx1txiNJCERunZR1nMdSzaAOOUWs2GvvyBSPrYHDIYM21TQFgdh22B2yWsBigw

