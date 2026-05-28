export const renderTemplate = (htmlTemplate, data) => {
  let rendered = htmlTemplate;
  for (const [key, value] of Object.entries(data)) {
    const regex = new RegExp(`{{${key}}}`, 'g');
    rendered = rendered.replace(regex, value);
  }
  return rendered;
};