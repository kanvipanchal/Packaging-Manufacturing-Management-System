const state = {
  token: null,
  users: [],
  suppliers: [],
  materials: [],
  products: [],
  inventory: [],
  purchases: [],
  production: [],
  compatibility: [],
  customers: []
};

const byId = (id) => document.getElementById(id);
const today = () => {
  const date = new Date();
  date.setMinutes(date.getMinutes() - date.getTimezoneOffset());
  return date.toISOString().slice(0, 10);
};

async function api(path, options = {}) {
  const headers = { ...(options.headers || {}) };
  if (state.token) headers.Authorization = `Bearer ${state.token}`;
  if (options.body) headers["Content-Type"] = "application/json";

  const response = await fetch(path, { ...options, headers });
  const text = await response.text();
  let data = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = text;
    }
  }
  if (response.status === 401) {
    state.token = null;
    showAuth();
  }
  if (!response.ok) {
    const message = data && typeof data === "object" ? data.error || data.message : data;
    throw new Error(message || `Request failed (${response.status})`);
  }
  return data;
}

function showNotice(message, isError = false) {
  const notice = byId("notice");
  notice.textContent = message;
  notice.classList.toggle("error", isError);
  notice.hidden = !message;
}

function showAuth() {
  byId("authView").hidden = false;
  byId("appView").hidden = true;
  byId("logoutButton").hidden = true;
}

function showApp() {
  byId("authView").hidden = true;
  byId("appView").hidden = false;
  byId("logoutButton").hidden = false;
  showPage("dashboard");
}

function showPage(name) {
  document.querySelectorAll(".page").forEach((page) => {
    page.hidden = page.id !== `page-${name}`;
  });
  document.querySelectorAll(".tab").forEach((tab) => {
    tab.classList.toggle("active", tab.dataset.page === name);
  });
}

function numberOrNull(value) {
  return value === "" || value == null ? null : Number(value);
}

function addOptions(select, rows, getLabel, placeholder = "Select an option") {
  select.replaceChildren();
  const first = document.createElement("option");
  first.value = "";
  first.textContent = placeholder;
  select.append(first);
  rows.forEach((row) => {
    const option = document.createElement("option");
    option.value = row.id;
    option.textContent = getLabel(row);
    select.append(option);
  });
}

function renderTable(targetId, columns, rows) {
  const target = byId(targetId);
  target.replaceChildren();
  const table = document.createElement("table");
  const head = document.createElement("thead");
  const headerRow = document.createElement("tr");
  columns.forEach((column) => {
    const cell = document.createElement("th");
    cell.textContent = column.label;
    headerRow.append(cell);
  });
  head.append(headerRow);
  table.append(head);

  const body = document.createElement("tbody");
  if (!rows.length) {
    const row = document.createElement("tr");
    const cell = document.createElement("td");
    cell.colSpan = columns.length;
    cell.className = "empty-cell";
    cell.textContent = "No records found.";
    row.append(cell);
    body.append(row);
  } else {
    rows.forEach((data) => {
      const row = document.createElement("tr");
      columns.forEach((column) => {
        const cell = document.createElement("td");
        const value = column.value(data);
        if (value instanceof Node) cell.append(value);
        else cell.textContent = value == null ? "-" : String(value);
        row.append(cell);
      });
      body.append(row);
    });
  }
  table.append(body);
  target.append(table);
}

function setSelectOptions() {
  addOptions(byId("materialSupplier"), state.suppliers, (row) => row.supplierName, "No supplier");
  addOptions(byId("spatialSupplier"), state.suppliers, (row) => row.supplierName);
  addOptions(byId("purchaseSupplier"), state.suppliers, (row) => row.supplierName);
  addOptions(byId("plsqlProduct"), state.products, (row) => `${row.productCode} - ${row.productName}`);
  addOptions(byId("productionProduct"), state.products, (row) => `${row.productCode} - ${row.productName}`);
  addOptions(byId("productionUser"), state.users, (row) => `${row.fullName} (${row.username})`);
  addOptions(byId("bomProduct"), state.products, (row) => `${row.productCode} - ${row.productName}`);
  addOptions(byId("bomMaterial"), state.materials, (row) => `${row.materialCode} - ${row.materialName}`);
  addOptions(byId("compatibilityContainer"), state.products, (row) => `${row.productCode} - ${row.productName}`);
  addOptions(byId("compatibilityComponent"), state.products, (row) => `${row.productCode} - ${row.productName}`);

  const purchaseItem = byId("purchaseItem");
  purchaseItem.replaceChildren();
  const empty = document.createElement("option");
  empty.value = "";
  empty.textContent = "Select a material or product";
  purchaseItem.append(empty);
  state.materials.forEach((row) => {
    const option = document.createElement("option");
    option.value = `material:${row.id}`;
    option.textContent = `Material: ${row.materialCode} - ${row.materialName}`;
    purchaseItem.append(option);
  });
  state.products.forEach((row) => {
    const option = document.createElement("option");
    option.value = `product:${row.id}`;
    option.textContent = `Product: ${row.productCode} - ${row.productName}`;
    purchaseItem.append(option);
  });

  const openOrders = state.production.filter((row) => ["PLANNED", "IN_PROGRESS"].includes(row.productionStatus));
  addOptions(byId("productionOrder"), openOrders, (row) => `${row.productionNumber} - ${row.product.productCode}`);
}

function renderData() {
  byId("supplierCount").textContent = state.suppliers.length;
  byId("materialCount").textContent = state.materials.length;
  byId("productCount").textContent = state.products.length;
  byId("inventoryCount").textContent = state.inventory.length;
  byId("productionCount").textContent = state.production.length;

  renderTable("suppliersTable", [
    { label: "Name", value: (row) => row.supplierName },
    { label: "Contact", value: (row) => row.contactPerson },
    { label: "Email", value: (row) => row.email },
    { label: "Status", value: (row) => row.status }
  ], state.suppliers);

  renderTable("materialsTable", [
    { label: "Code", value: (row) => row.materialCode },
    { label: "Name", value: (row) => row.materialName },
    { label: "Unit", value: (row) => row.unit },
    { label: "Cost", value: (row) => row.unitCost },
    { label: "Supplier", value: (row) => row.supplier && row.supplier.supplierName }
  ], state.materials);

  renderTable("productsTable", [
    { label: "Code", value: (row) => row.productCode },
    { label: "Name", value: (row) => row.productName },
    { label: "Type", value: (row) => row.productType },
    { label: "Material", value: (row) => row.material },
    { label: "Capacity (ml)", value: (row) => row.capacityMl },
    { label: "Cost", value: (row) => row.unitCost },
    { label: "Status", value: (row) => row.status }
  ], state.products);

  const inventoryRows = state.inventory.map((row) => {
    const item = row.product || row.material;
    return {
      code: item && (item.productCode || item.materialCode),
      name: item && (item.productName || item.materialName),
      kind: row.product ? "Product" : "Material",
      quantity: row.quantityAvailable,
      minimum: row.minimumStock,
      unit: row.unit
    };
  });
  renderTable("inventoryTable", [
    { label: "Type", value: (row) => row.kind },
    { label: "Code", value: (row) => row.code },
    { label: "Item", value: (row) => row.name },
    { label: "Available", value: (row) => row.quantity },
    { label: "Minimum", value: (row) => row.minimum },
    { label: "Unit", value: (row) => row.unit }
  ], inventoryRows);

  renderTable("purchasesTable", [
    { label: "Number", value: (row) => row.purchaseNumber },
    { label: "Supplier", value: (row) => row.supplier && row.supplier.supplierName },
    { label: "Date", value: (row) => row.purchaseDate },
    { label: "Total", value: (row) => row.totalAmount },
    { label: "Status", value: (row) => row.purchaseStatus }
  ], state.purchases);

  renderTable("productionTable", [
    { label: "Number", value: (row) => row.productionNumber },
    { label: "Product", value: (row) => row.product && row.product.productName },
    { label: "Planned", value: (row) => row.quantityPlanned },
    { label: "Produced", value: (row) => row.quantityProduced },
    { label: "Rejected", value: (row) => row.quantityRejected },
    { label: "Date", value: (row) => row.productionDate },
    { label: "Status", value: (row) => row.productionStatus },
    {
      label: "Action",
      value: (row) => {
        if (!["PLANNED", "IN_PROGRESS"].includes(row.productionStatus)) return "-";
        const button = document.createElement("button");
        button.type = "button";
        button.className = "button secondary";
        button.textContent = "Select to complete";
        button.addEventListener("click", () => {
          byId("productionOrder").value = row.id;
          byId("quantityProduced").value = row.quantityPlanned;
          byId("completeProductionForm").scrollIntoView({ behavior: "smooth", block: "center" });
        });
        return button;
      }
    }
  ], state.production);

  renderTable("compatibilityTable", [
    { label: "Container", value: (row) => row.container && row.container.productName },
    { label: "Component", value: (row) => row.component && row.component.productName },
    { label: "Type", value: (row) => row.compatibilityType },
    { label: "Notes", value: (row) => row.notes }
  ], state.compatibility);

  renderTable("customersTable", [
    { label: "Customer", value: (row) => row.customerName },
    { label: "Company", value: (row) => row.companyName },
    { label: "Phone", value: (row) => row.phone },
    { label: "Email", value: (row) => row.email },
    { label: "City", value: (row) => row.city },
    { label: "Status", value: (row) => row.status },
    { label: "Actions", value: (row) => {
      const wrap = document.createElement("div"); wrap.className = "table-actions";
      const edit = document.createElement("button"); edit.type="button"; edit.className="button secondary"; edit.textContent="Edit";
      edit.addEventListener("click",()=> {
        const f=byId("customerForm");
        ["customerName","companyName","phone","email","address","city","state","customerType","status"].forEach(k=>f.elements[k].value=row[k]||"");
        f.dataset.editId=row.id; f.querySelector("button[type=submit]").textContent="Update customer";
        f.scrollIntoView({behavior:"smooth",block:"center"});
      });
      const del=document.createElement("button"); del.type="button"; del.className="button danger"; del.textContent="Delete";
      del.addEventListener("click",async()=>{if(!confirm("Delete this customer from Oracle and MongoDB?"))return;try{await api(`/api/customers/${row.id}`,{method:"DELETE"});await refreshData();showNotice("Customer deleted from Oracle and MongoDB.");}catch(e){showNotice(e.message,true);}});
      wrap.append(edit,del); return wrap;
    }}
  ], state.customers);
  setSelectOptions();
}

async function refreshData() {
  const [users, suppliers, materials, products, inventory, purchases, production, compatibility, value, lowStock, customers] = await Promise.all([
    api("/api/users"),
    api("/api/suppliers"),
    api("/api/materials"),
    api("/api/products"),
    api("/api/inventory"),
    api("/api/purchases"),
    api("/api/production"),
    api("/api/compatibility"),
    api("/api/inventory/value"),
    api("/api/inventory/low-stock"),
    api("/api/customers")
  ]);
  state.users = users;
  state.suppliers = suppliers;
  state.materials = materials;
  state.products = products;
  state.inventory = inventory;
  state.purchases = purchases;
  state.production = production;
  state.compatibility = compatibility;
  state.customers = customers;
  byId("inventoryValue").textContent = value.inventoryValue;
  byId("lowStockCount").textContent = lowStock.length;
  renderData();
  await loadMongoCollections();
}

function setTodayDefaults() {
  byId("purchaseDate").value = today();
  byId("productionDate").value = today();
}

function handleSubmit(formId, action, successMessage) {
  byId(formId).addEventListener("submit", async (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    showNotice("");
    try {
      await action(new FormData(form));
      form.reset();
      setTodayDefaults();
      await refreshData();
      showNotice(successMessage);
    } catch (error) {
      showNotice(error.message, true);
    }
  });
}

async function loadMongoCollections() {
  const names=await api("/api/nosql/collections"), select=byId("mongoCollection"), current=select.value;
  select.replaceChildren(new Option("Select collection",""));
  names.forEach(n=>select.add(new Option(n,n)));
  if(names.includes(current)) select.value=current;
}
async function loadMongoDocuments(name) {
  if(!name){byId("mongoDataTable").textContent="Select a collection to inspect its documents.";return;}
  try {
    const docs=await api(`/api/nosql/${encodeURIComponent(name)}`);
    if(!docs.length){byId("mongoDataTable").textContent="No documents in this collection.";return;}
    const keys=[...new Set(docs.flatMap(d=>Object.keys(d)))];
    renderTable("mongoDataTable",keys.map(k=>({label:k,value:r=>typeof r[k]==="object"?JSON.stringify(r[k]):r[k]})),docs);
  } catch(e){showNotice(e.message,true);}
}
byId("mongoCollection").addEventListener("change",e=>loadMongoDocuments(e.target.value));
byId("refreshMongoButton").addEventListener("click",async()=>{try{await loadMongoCollections();await loadMongoDocuments(byId("mongoCollection").value);showNotice("MongoDB data refreshed.");}catch(e){showNotice(e.message,true);}});

byId("customerForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const form=event.currentTarget, values=new FormData(form), payload={};
  ["customerName","companyName","phone","email","address","city","state","customerType","status"].forEach(k=>payload[k]=values.get(k));
  try {
    const id=form.dataset.editId;
    await api(id?`/api/customers/${id}`:"/api/customers",{method:id?"PUT":"POST",body:JSON.stringify(payload)});
    delete form.dataset.editId; form.reset(); form.querySelector("button[type=submit]").textContent="Save customer";
    await refreshData(); showNotice("Customer saved to Oracle and MongoDB.");
  } catch(error){showNotice(error.message,true);}
});
byId("customerCancelButton").addEventListener("click",()=>{const f=byId("customerForm");delete f.dataset.editId;f.reset();f.querySelector("button[type=submit]").textContent="Save customer";});

byId("loginForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  showNotice("");
  const values = new FormData(event.currentTarget);
  try {
    const result = await api("/api/auth/login", {
      method: "POST",
      body: JSON.stringify({ username: values.get("username"), password: values.get("password") })
    });
    state.token = result.token;
    showApp();
    await refreshData();
    showNotice(`Signed in as ${result.username}.`);
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("registerForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  showNotice("");
  const values = new FormData(event.currentTarget);
  try {
    await api("/api/auth/register", {
      method: "POST",
      body: JSON.stringify({
        fullName: values.get("fullName"),
        username: values.get("username"),
        email: values.get("email"),
        password: values.get("password"),
        role: values.get("role")
      })
    });
    byId("registerForm").reset();
    byId("registerForm").hidden = true;
    byId("loginForm").hidden = false;
    showNotice("Account created. Sign in with your new username.");
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("showRegisterButton").addEventListener("click", () => {
  byId("loginForm").hidden = true;
  byId("registerForm").hidden = false;
  showNotice("");
});
byId("showLoginButton").addEventListener("click", () => {
  byId("registerForm").hidden = true;
  byId("loginForm").hidden = false;
  showNotice("");
});

byId("logoutButton").addEventListener("click", () => {
  state.token = null;
  byId("loginForm").reset();
  showNotice("");
  showAuth();
});
document.querySelectorAll(".tab").forEach((tab) => {
  tab.addEventListener("click", () => showPage(tab.dataset.page));
});
byId("refreshButton").addEventListener("click", async () => {
  try {
    await refreshData();
    showNotice("Data refreshed.");
  } catch (error) {
    showNotice(error.message, true);
  }
});

handleSubmit("supplierForm", (values) => api("/api/suppliers", {
  method: "POST",
  body: JSON.stringify({
    supplierName: values.get("supplierName"),
    contactPerson: values.get("contactPerson"),
    phone: values.get("phone"),
    email: values.get("email"),
    address: values.get("address"),
    status: values.get("status")
  })
}), "Supplier saved.");

handleSubmit("materialForm", (values) => api("/api/materials", {
  method: "POST",
  body: JSON.stringify({
    materialName: values.get("materialName"),
    materialCode: values.get("materialCode"),
    materialType: values.get("materialType"),
    unit: values.get("unit"),
    unitCost: numberOrNull(values.get("unitCost")),
    supplier: values.get("supplierId") ? { id: Number(values.get("supplierId")) } : null,
    status: values.get("status")
  })
}), "Material saved.");

handleSubmit("productForm", (values) => api("/api/products", {
  method: "POST",
  body: JSON.stringify({
    productCode: values.get("productCode"),
    productName: values.get("productName"),
    productType: values.get("productType"),
    material: values.get("material"),
    weightG: numberOrNull(values.get("weightG")),
    capacityMl: numberOrNull(values.get("capacityMl")),
    heightMm: numberOrNull(values.get("heightMm")),
    diameterMm: numberOrNull(values.get("diameterMm")),
    neckFinish: values.get("neckFinish"),
    unitCost: numberOrNull(values.get("unitCost")),
    status: values.get("status")
  })
}), "Product saved.");

handleSubmit("purchaseForm", (values) => {
  const [kind, id] = values.get("purchaseItem").split(":");
  return api("/api/purchases", {
    method: "POST",
    body: JSON.stringify({
      supplierId: Number(values.get("supplierId")),
      purchaseNumber: `PO-WEB-${Date.now()}`,
      purchaseDate: values.get("purchaseDate"),
      remarks: values.get("remarks"),
      items: [{
        materialId: kind === "material" ? Number(id) : null,
        productId: kind === "product" ? Number(id) : null,
        quantity: numberOrNull(values.get("quantity")),
        unitPrice: numberOrNull(values.get("unitPrice"))
      }]
    })
  });
}, "Purchase saved and inventory updated.");

handleSubmit("productionForm", (values) => api("/api/production", {
  method: "POST",
  body: JSON.stringify({
    productId: Number(values.get("productId")),
    quantityPlanned: numberOrNull(values.get("quantityPlanned")),
    productionDate: values.get("productionDate"),
    remarks: values.get("remarks"),
    createdBy: Number(values.get("createdBy"))
  })
}), "Production planned.");

handleSubmit("completeProductionForm", (values) => api(`/api/production/${values.get("productionId")}/complete`, {
  method: "POST",
  body: JSON.stringify({
    quantityProduced: numberOrNull(values.get("quantityProduced")),
    quantityRejected: numberOrNull(values.get("quantityRejected")),
    remarks: values.get("completionRemarks")
  })
}), "Production completed and inventory updated.");

handleSubmit("bomForm", async (values) => {
  const result = await api("/api/bom", {
    method: "POST",
    body: JSON.stringify({
      product: { id: Number(values.get("productId")) },
      material: { id: Number(values.get("materialId")) },
      quantityRequired: numberOrNull(values.get("quantityRequired")),
      unit: values.get("unit"),
      wastagePercentage: numberOrNull(values.get("wastagePercentage"))
    })
  });
  await loadBom(result.product.id);
}, "BOM row saved.");

handleSubmit("compatibilityForm", (values) => api("/api/compatibility", {
  method: "POST",
  body: JSON.stringify({
    container: { id: Number(values.get("containerId")) },
    component: { id: Number(values.get("componentId")) },
    compatibilityType: values.get("compatibilityType"),
    notes: values.get("notes")
  })
}), "Compatibility saved.");

async function loadBom(productId) {
  const rows = await api(`/api/bom/${productId}`);
  renderTable("bomOutput", [
    { label: "Material", value: (row) => row.material && row.material.materialName },
    { label: "Quantity", value: (row) => row.quantityRequired },
    { label: "Unit", value: (row) => row.unit },
    { label: "Wastage (%)", value: (row) => row.wastagePercentage }
  ], rows);
}

byId("bomProduct").addEventListener("change", async (event) => {
  if (!event.currentTarget.value) {
    byId("bomOutput").replaceChildren();
    return;
  }
  try {
    await loadBom(event.currentTarget.value);
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("requirementsButton").addEventListener("click", async () => {
  const productId = byId("bomProduct").value;
  if (!productId) {
    showNotice("Choose a product first.", true);
    return;
  }
  try {
    const quantity = encodeURIComponent(byId("requirementQuantity").value || "1");
    const result = await api(`/api/bom/${productId}/requirements?quantity=${quantity}`);
    byId("bomOutput").textContent = JSON.stringify(result, null, 2);
    showNotice("");
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("productionOrder").addEventListener("change", (event) => {
  const order = state.production.find((row) => String(row.id) === event.currentTarget.value);
  if (order) byId("quantityProduced").value = order.quantityPlanned;
});

function renderSpatialLocations(rows) {
  renderTable("spatialLocationsTable", [
    { label: "Supplier", value: (row) => row.supplierName },
    { label: "Location", value: (row) => row.locationName },
    { label: "City", value: (row) => row.city },
    { label: "Longitude", value: (row) => row.longitude },
    { label: "Latitude", value: (row) => row.latitude }
  ], rows);
}

async function loadSpatialData() {
  const [facilities, locations] = await Promise.all([
    api("/api/spatial/facilities"),
    api("/api/spatial/locations")
  ]);
  addOptions(byId("spatialFacility"), facilities, (row) => `${row.name} - ${row.city}`);
  renderSpatialLocations(locations);
}

async function runSpatialSearch(nearest) {
  const facilityId = byId("spatialFacility").value;
  if (!facilityId) {
    showNotice("Load spatial data and choose a facility first.", true);
    return;
  }
  const distance = encodeURIComponent(byId("spatialDistance").value || "50");
  const path = nearest
    ? `/api/spatial/nearest-suppliers?facilityId=${facilityId}&limit=5`
    : `/api/spatial/suppliers-within?facilityId=${facilityId}&distanceKm=${distance}`;
  try {
    const rows = await api(path);
    renderTable("spatialResults", [
      { label: "Supplier", value: (row) => row.supplierName },
      { label: "Location", value: (row) => row.locationName },
      { label: "City", value: (row) => row.city },
      { label: "Direction", value: (row) => row.direction },
      { label: "Distance (km)", value: (row) => row.distanceKm }
    ], rows);
    showNotice(`${rows.length} spatial result(s).`);
  } catch (error) {
    showNotice(error.message, true);
  }
}

byId("loadSpatialButton").addEventListener("click", async () => {
  try {
    await loadSpatialData();
    showNotice("Spatial facilities and supplier points loaded.");
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("spatialLocationForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const form = event.currentTarget;
  const values = new FormData(form);
  try {
    await api("/api/spatial/locations", {
      method: "POST",
      body: JSON.stringify({
        supplierId: Number(values.get("supplierId")),
        locationName: values.get("locationName"),
        address: values.get("address"),
        city: values.get("city"),
        state: values.get("state"),
        country: values.get("country"),
        postalCode: values.get("postalCode"),
        longitude: Number(values.get("longitude")),
        latitude: Number(values.get("latitude"))
      })
    });
    form.reset();
    await loadSpatialData();
    showNotice("Spatial point saved.");
  } catch (error) {
    showNotice(error.message, true);
  }
});

byId("spatialRadiusButton").addEventListener("click", () => runSpatialSearch(false));
byId("spatialNearestButton").addEventListener("click", () => runSpatialSearch(true));

async function runPlsqlDemo(path) {
  try {
    const result = await api(path);
    byId("plsqlOutput").textContent = JSON.stringify(result, null, 2);
    showNotice("PL/SQL demonstration completed.");
  } catch (error) {
    showNotice(error.message, true);
  }
}

byId("plsqlAnalysisButton").addEventListener("click", () => {
  const productId = byId("plsqlProduct").value;
  if (!productId) {
    showNotice("Choose a product first.", true);
    return;
  }
  const quantity = encodeURIComponent(byId("plsqlQuantity").value || "100");
  runPlsqlDemo(`/api/plsql/product-analysis?productId=${productId}&quantity=${quantity}`);
});

byId("plsqlRequirementsButton").addEventListener("click", () => {
  const productId = byId("plsqlProduct").value;
  if (!productId) {
    showNotice("Choose a product first.", true);
    return;
  }
  const quantity = encodeURIComponent(byId("plsqlQuantity").value || "100");
  runPlsqlDemo(`/api/plsql/production-materials?productId=${productId}&quantity=${quantity}`);
});

byId("plsqlValueButton").addEventListener("click", () => runPlsqlDemo("/api/plsql/inventory-value"));
byId("plsqlAvailableStockButton").addEventListener("click", () => runPlsqlDemo("/api/plsql/available-stock"));
byId("plsqlValuationButton").addEventListener("click", () => runPlsqlDemo("/api/plsql/inventory-valuation"));
byId("plsqlLowStockButton").addEventListener("click", () => runPlsqlDemo("/api/plsql/low-stock?thresholdPct=100"));

document.querySelectorAll("[data-report]").forEach((button) => {
  button.addEventListener("click", async () => {
    const report = button.dataset.report;
    try {
      const result = await api(`/api/reports/${report}`);
      byId("reportTitle").textContent = button.textContent;
      byId("reportOutput").textContent = JSON.stringify(result, null, 2);
      showNotice("");
    } catch (error) {
      showNotice(error.message, true);
    }
  });
});

setTodayDefaults();
showAuth();
