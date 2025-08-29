document.addEventListener("DOMContentLoaded", () => {
  const message = document.createElement("p");
  message.textContent = "✅ JavaScript loaded!";
  message.style.color = "green";
  document.body.appendChild(message);

  console.log("✅ main.js is working!");
});
