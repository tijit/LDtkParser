enum __LDTK_EDGE_CLASS {
	NONE,
	TREE,
	BACK,
	FORWARD,
	CROSS,
	
	E_NUM,
}

function __ldtk_ent_graph() constructor {
	// graph data
	directed = true;
	
	vertices = 0;
	vertexDat = [ ];
	iidMap = { };
	
	edges = [ ];
	
	degreeOut = [ ];
	degreeIn = [ ];
	
	// traversal data, see initSearch()
	finished = false;
	parents = undefined;
	disco = undefined;
	entryTimes = undefined;
	exitTimes = undefined;
	dfsTime = 0;
	processVertexEarly = undefined; // function(v0)
	processVertexLate = undefined; // function(v0)
	processEdge = undefined; // function(v0, v1)
	components = [ ]; // TODO: unused
	sccStack = [ ];
	strongComponents = [ ];
	strongComponentCount = 0;
	
	static addVertex = function(iid) {
		// dont add if iid already present
		if (iidMap[$ iid] != undefined) {
			return iidMap[$ iid];
		}
		var v0 = vertices;
		
		vertexDat[v0] = {
			iid,
		};
		
		iidMap[$ iid] = v0;
		edges[v0] = noone;
		degreeIn[v0] = 0;
		degreeOut[v0] = 0;
		
		vertices++;
		
		return v0;
	};
	
	static insertEdge = function(iid0, iid1, gm_field_name) {
		var v0 = iidMap[$ iid0] ?? addVertex(iid0);
		var v1 = iidMap[$ iid1] ?? addVertex(iid1);
		
		degreeOut[v0]++;
		degreeIn[v1]++;
		
		var p = {
			v1,
			next: edges[v0],
			ent_iid: iid1,
			gm_field_name,
			gm_instance_id: noone, // unused?
			classification: __LDTK_EDGE_CLASS.NONE,
		};
		
		edges[v0] = p;
		
		// we will only be doing directed graphs here
		//if (_directed == false) {
			//insertEdge(iid1, iid0, gm_field_name, true);
		//}
	};
	
	static edgeExists = function(v0, v1) {
		var p = edges[v0];
		while (p != noone) {
			if (p.v1 == v1) {
				return true;
			}
			p = p.next;
		}
		return false;
	};
	
	static edgeExistsIid = function(iid0, iid1) {
		var v0 = iidMap[$ iid0];
		var v1 = iidMap[$ iid1];
		if (v0 == undefined || v1 == undefined) {
			return false;
		}
		return edgeExists(v0, v1);
	};
	
	static checkForCycles = function() {
		initSearch();
		
		hasCycles = false;
		
		processEdge = function(v0, v1) {
			if (disco[v1] == 2) {
				hasCycles = true;
				finished = true;
			}
		};
		
		for (var i = 0; i < vertices; i++) {
			if (disco[i] == 0) {
				bfs(i);
			}
		}
		
		show_debug_message($"graph has cycles: {hasCycles ? "YES" : "NO"}");
		
		return hasCycles;
	};
	
	static initSearch = function() {
		// stop traversing early?
		finished = false;
		
		// vertex discovery ( 0 == undiscovered, 1 == discovered, 2 == processed )
		disco = array_create(vertices, 0);
		
		// parents tree from given search order
		parents = array_create(vertices, -1);
		
		// connected components
		components = [ ];
		
		// strongly connected components
		sccStack = [ ];
		strongComponents = [ ];
		strongComponentCount = 0;
		
		// DFS entry/exit times
		entryTimes = array_create(vertices, -1);
		exitTimes = array_create(vertices, -1);
		dfsTime = 0;
		var i = 0; repeat(vertices) {
			var p = edges[i];
			while (p != noone) {
				p.classification = __LDTK_EDGE_CLASS.NONE;
				p = p.next;
			}
		}
		
		processVertexEarly = undefined;
		processVertexLate = undefined;
		processEdge = undefined;
	};
	
	static bfs = function(start) {
		var q = [ start ];
		while (array_length(q) > 0) {
			var v0 = array_shift(q);
			
			disco[v0] = 2;
			
			if (processVertexEarly != undefined) processVertexEarly(v0);
			
			var p = edges[v0];
			while (p != noone) {
				var v1 = p.v1;
				if (directed || disco[v1] == 2) {
					if (processEdge != undefined) processEdge(v0, v1);
				}
				if (disco[v1] == 0) {
					disco[v1] = 1;
					array_push(q, v1);
					parents[v1] = v0;
				}
				p = p.next;
			}
			if (processVertexLate != undefined) processVertexLate(v0);
		}
	};
	
	static dfs = function(v0) {
		if (finished) return;
		
		disco[v0] = 1;
		dfsTime++;
		entryTimes[v0] = dfsTime;
		
		if (processVertexEarly != undefined) processVertexEarly(v0);
		var p = edges[v0];
		while (p != noone) {
			v1 = p.v1;
			
			if (disco[v1] < 1) {
				parents[v1] = v0;
				p.classification = classifyEdge(v0, v1);
				if (processEdge != undefined) processEdge(v0, v1);
				dfs(v1);
			}
			else if ( (disco[v1] < 2 && parents[v0] != v1) || directed) {
				p.classification = classifyEdge(v0, v1);
				if (processEdge != undefined) processEdge(v0, v1);
			}
			
			if (finished) return;
			
			p = p.next;
		}
		if (processVertexLate != undefined) processVertexLate(v0);
		
		dfsTime++;
		exitTimes[v0] = dfsTime;
		
		disco[v0] = 2;
	};
	
	static classifyEdge = function(v0, v1) {
		if (parents[v1] == v0) return __LDTK_EDGE_CLASS.TREE;
		// discovered && !processed
		if (disco[v1] == 1) return __LDTK_EDGE_CLASS.BACK; 
		// processed(y) && entryTime(y) > entryTime(x)
		if (disco[v1] == 2 && entryTimes[v1] > entryTimes[v0]) return __LDTK_EDGE_CLASS.FORWARD;
		// processed(y) && entryTime(y) < entryTime(x)
		if (disco[v1] == 2 && entryTimes[v1] < entryTimes[v0]) return __LDTK_EDGE_CLASS.CROSS;
		
		return __LDTK_EDGE_CLASS.NONE;
	};
	
	// tarjan SCC algorithm
	static stronglyConnectedComponents = function() {
		initSearch();
		
		processEdge = function(v0, v1) {
			var classification = classifyEdge(v0, v1);
			
			if (classification = __LDTK_EDGE_CLASS.BACK) {
				if (entryTimes[v1] < entryTimes[ vertexDat[v0].low ]) {
					vertexDat[v0].low = v1;
				}
			}
			
			if (classification == __LDTK_EDGE_CLASS.CROSS) {
				if (vertexDat[v1].scc == -1) {
					if (entryTimes[v1] < entryTimes[ vertexDat[v0].low ]) {
						vertexDat[v0].low = v1;
					}
				}
			}
		};
		
		processVertexEarly = function(v0) {
			array_push(sccStack, v0);
		};
		
		processVertexLate = function(v0) {
			if (vertexDat[v0].low == v0) {
				popComponent(v0);
			}
			if (parents[v0] > 0) {
				if (entryTimes[ vertexDat[v0].low ] < entryTimes[ vertexDat[ parents[v0] ].low ]) {
					vertexDat[ parents[v0] ].low = vertexDat[v0].low;
				}
			}
		};
		
		var iterationOrder = [];
		for (var i = 0; i < vertices; i++) {
			vertexDat[i].scc = -1; // component index each vertex belongs to
			vertexDat[i].low = i; // oldest vertex in component of vertex
			iterationOrder[i] = i;
		}
		
		// put all the things with nothing pointing to it at the start
		array_sort(iterationOrder, function(a,b) {
			var sgn = degreeIn[a] - degreeIn[b];
			if (sgn == 0) sgn = degreeOut[a] - degreeOut[b];
			return sgn;
		});
		
		for (var i = 0; i < vertices; i++) {
			var i2 = iterationOrder[i];
			if (disco[i2] == 0) {
				dfs(i2);
			}
		}
	};
	
	// used in stronglyConnectedComponents
	static popComponent = function(v0) {
		var t;
		
		var si = strongComponentCount;
		strongComponentCount++;
		
		vertexDat[v0].scc = strongComponentCount;
		strongComponents[si] = [ v0 ];
		while (true) {
			t = array_pop(sccStack);
			if (t == v0) break;
			array_push(strongComponents[si], t);
			vertexDat[t].scc = strongComponentCount;
		}
	};
	
	static getInstationOrder = function() {
		__order = [];
		
		stronglyConnectedComponents();
		
		// process components
		condensedVerts = [];
		
		for (var i = 0; i < strongComponentCount; i++) {
			if (array_length(strongComponents[i]) > 1) {
				array_push(condensedVerts, i);
			}
		}
		
		processVertexEarly = undefined;
		processEdge = undefined;
		processVertexLate = function(v0) {
			//array_push(__order, vertexDat[v0].iid);
			if (!array_contains(__order, v0)) {
				array_push(__order, v0);
				var si = vertexDat[v0].scc;
				if (array_contains(condensedVerts, si)) {
					array_delete(condensedVerts, array_get_index(condensedVerts, si), 1);
					for (var i = 0; i < array_length(strongComponents[si]); i++) {
						var sv = strongComponents[si][i];
						if (!array_contains(__order, sv)) array_push(__order, sv);
					}
				}
			}
		};
		
		// reset vertex discovery
		disco = array_create(vertices, 0);
		
		for (var i = 0; i < vertices; i++) {
			if (disco[i] == 0) {
				if (vertexDat[i].low > -1) {
					dfs(vertexDat[i].low);
				}
				else {
					dfs(i);
				}
			}
		}
		
		return __order;
	};
}
